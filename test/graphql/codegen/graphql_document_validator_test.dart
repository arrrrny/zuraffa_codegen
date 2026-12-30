import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_document_validator.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_slice_generator.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/sdl/sdl_parser.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

/// Minimal schema exercising both validation rules:
///  - [FeedResult] members implement [ErrorResult], so an interface spread on
///    the union is legal (rule 5);
///  - [SearchResult] does not list [CurrentUser], so spreading it there is
///    impossible (rule 4);
///  - [PasswordValidationFailedError] is absent from the schema, so spreading
///    it is an unknown type (rules 2/3);
///  - [Order] is a concrete object type, so a known inline spread passes
///    (rule 1).
const String _schemaSdl = '''
interface ErrorResult {
  message: String
}

type CurrentUser implements ErrorResult {
  id: ID!
  name: String
}

type OtherResult implements ErrorResult {
  id: ID!
}

type ThirdResult {
  id: ID!
}

union FeedResult = CurrentUser | OtherResult
union SearchResult = OtherResult | ThirdResult

type Order {
  id: ID!
  items: [String]
}

type UpdateOrderItemsResult {
  order: Order
}

type Query {
  feed: FeedResult
  search: SearchResult
  updateOrderItems: UpdateOrderItemsResult
}
''';

GraphQLSchema _schema() => SdlParser.parse(_schemaSdl);

GraphqlDocument _doc(String source) => GraphqlDocumentParser.parse(source);

/// The vendure #2179 consumer document: `resetPassword` spreads
/// `PasswordValidationFailedError`, a type present in neither SDL fixture.
const String _badVendureDocument = '''
query BadVendure {
  feed {
    ... on PasswordValidationFailedError {
      errorCode
      message
    }
  }
}
''';

void main() {
  test('known type spreads pass', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    // `... on Order` sits on the concrete `Order` returned by
    // UpdateOrderItemsResult.order — the parent and the type condition agree.
    validator.validate(
      _doc('''
      query GetOrder {
        updateOrderItems {
          order {
            ... on Order {
              id
            }
          }
        }
      }
    '''),
    );
  });

  test('unknown inline type fails naming the document and type', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    expect(
      () => validator.validate(_doc(_badVendureDocument)),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('spreads unknown type "PasswordValidationFailedError"'),
        ),
      ),
    );
  });

  test('unknown fragment-definition type fails', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    expect(
      () => validator.validate(
        _doc('''
        query KeepAlive {
          feed {
            ... on CurrentUser {
              id
            }
          }
        }
        fragment NoSuchFragment on NoSuchType {
          id
        }
      '''),
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('NoSuchType'),
        ),
      ),
    );
  });

  test('impossible union spread fails', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    expect(
      () => validator.validate(
        _doc('''
        query BadUnion {
          search {
            ... on CurrentUser {
              id
            }
          }
        }
      '''),
      ),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          allOf([
            contains('cannot be spread on'),
            contains('SearchResult'),
            contains('CurrentUser'),
          ]),
        ),
      ),
    );
  });

  test('interface spread on a union passes', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    // Both FeedResult members implement ErrorResult, so the interface spread
    // is legal even though ErrorResult is not a union member.
    expect(
      () => validator.validate(
        _doc('''
        query GoodInterface {
          feed {
            ... on ErrorResult {
              message
            }
          }
        }
      '''),
      ),
      returnsNormally,
    );
  });

  test('interface parent allows implementing object spread passes', () {
    // UrlTemplate is an interface; ProductUrlTemplate implements it. Spreading
    // the implementing object on the interface is valid GraphQL (PossibleTypeSpreads)
    // — the vendure UrlEndpoint document does exactly this and must not be
    // rejected.
    final schema = SdlParser.parse('''
      interface UrlTemplate {
        template: String
      }
      type ProductUrlTemplate implements UrlTemplate {
        template: String
      }
      type Query {
        urlTemplate: UrlTemplate
      }
    ''');
    final validator = GraphqlDocumentValidator(schema: schema);
    validator.validate(
      _doc('''
      query Q {
        urlTemplate {
          ... on ProductUrlTemplate {
            template
          }
        }
      }
    '''),
    );
  });

  test('all violations reported at once', () {
    final validator = GraphqlDocumentValidator(schema: _schema());
    final impossibleSpread = _doc('''
      query BadUnion {
        search {
          ... on CurrentUser {
            id
          }
        }
      }
    ''');
    expect(
      () =>
          validator.validateAll([_doc(_badVendureDocument), impossibleSpread]),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          allOf([
            contains('spreads unknown type "PasswordValidationFailedError"'),
            contains("cannot be spread on 'SearchResult'"),
          ]),
        ),
      ),
    );
  });

  test('generate() itself fails', () {
    final schema = _schema();
    expect(
      () => GraphqlSliceGenerator(schema: schema)
          .generate(GraphqlSliceConfig(documents: [_doc(_badVendureDocument)])),
      throwsA(
        isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('spreads unknown type "PasswordValidationFailedError"'),
        ),
      ),
    );
  });
}
