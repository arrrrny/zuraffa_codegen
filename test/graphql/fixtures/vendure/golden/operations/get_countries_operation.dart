import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

part 'get_countries_operation.zorphy.dart';

@ZorphyValue()
abstract class $GetCountriesData {
  List<$GetCountriesDataAvailableCountries> get availableCountries;
}

@ZorphyValue()
abstract class $GetCountriesDataAvailableCountries {
  String get id;
  String get code;
  String get name;
}

const String getCountriesDocument =
    'query GetCountries {\n  availableCountries {\n    id\n    code\n    name\n  }\n}\n';
const String getCountriesApqHash =
    '47b826b1ff38112680bfd7312b7ba4d1cb7e04559218a4edf6b3a4281a62804c';
const GraphqlOperation<Map<String, Object?>, GetCountriesData>
getCountriesOperation =
    GraphqlOperation<Map<String, Object?>, GetCountriesData>(
      document: getCountriesDocument,
      operationName: 'GetCountries',
      decodeData: GetCountriesData.fromWire,
    );
