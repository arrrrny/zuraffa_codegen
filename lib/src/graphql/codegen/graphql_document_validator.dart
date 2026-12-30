import '../document/graphql_document.dart';
import '../types/graphql_type.dart';

/// Validates executable documents against the schema before anything is
/// emitted: the two GraphQL validation rules a slice generator can break
/// silently — a spread on an unknown type, and a spread impossible on its
/// parent (union member / implemented interface).
///
/// RED-PHASE STUB: the rules land with the fix commit; this body exists so
/// the regression tests compile and fail for the right reason first.
final class GraphqlDocumentValidator {
  const GraphqlDocumentValidator({required this.schema});

  /// The schema the documents are validated against.
  final GraphQLSchema schema;

  /// Throws [ArgumentError] naming every violation in [document].
  void validate(GraphqlDocument document) {}

  /// Throws one [ArgumentError] joining every violation across [documents].
  void validateAll(List<GraphqlDocument> documents) {}
}