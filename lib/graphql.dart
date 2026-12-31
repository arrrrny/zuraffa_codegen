/// The GraphQL schema → Zorphy/Dart slice generator (public surface).
///
/// SDL in, typed entities and `GraphqlOperation` descriptors out. Consumed
/// by `arrrrny/zuraffa_vendure`'s `tool/generate_shop_api.dart`; the
/// runtime driver lives in `zuraffa_graphql`.
library;

export 'src/graphql/sdl/sdl_parser.dart';
export 'src/graphql/types/graphql_type.dart';
export 'src/graphql/document/graphql_document.dart';
export 'src/graphql/mapping/type_mapper.dart';
export 'src/graphql/codegen/graphql_slice_generator.dart';
