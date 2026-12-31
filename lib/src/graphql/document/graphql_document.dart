/// The GraphQL executable-document model and its parser.
///
/// Operations are authored as ordinary `.graphql` documents and parsed into
/// this tree, which the operation emitter then types against the schema and
/// the document printer normalizes for Automatic Persisted Queries. Fragments
/// stay as definitions: the printer appends every fragment a document
/// references, so the printed document is self-contained and its SHA-256 is
/// stable.
library;

part 'graphql_document_reader.dart';

/// The three executable operation kinds.
enum GraphqlDocumentKind { query, mutation, subscription }

/// A parsed executable document: operations plus the fragments they may use.
final class GraphqlDocument {
  const GraphqlDocument({required this.operations, required this.fragments});

  /// Every operation definition, in source order.
  final List<GraphqlOperationNode> operations;

  /// Every fragment definition, keyed by its name.
  final Map<String, GraphqlFragmentNode> fragments;

  /// The single operation named [name], or the only operation when [name] is
  /// null.
  ///
  /// Throws [GraphqlDocumentError] when the name is absent, the document has
  /// several operations and none was named, or two operations share a name.
  GraphqlOperationNode operation([String? name]) {
    if (name != null) {
      final matches = operations.where((op) => op.name == name).toList();
      if (matches.length == 1) return matches.single;
      throw GraphqlDocumentError(
        matches.isEmpty
            ? "No operation named '$name' in the document."
            : "The operation name '$name' is declared more than once.",
      );
    }
    if (operations.length == 1) return operations.single;
    throw GraphqlDocumentError(
      'The document declares ${operations.length} operations; name one.',
    );
  }
}

/// One operation definition: `query Name($var: Type) { … }`.
final class GraphqlOperationNode {
  const GraphqlOperationNode({
    required this.name,
    required this.kind,
    required this.variables,
    required this.selection,
    this.directives = const [],
  });

  /// The operation name (required by this generator: it names the emitted
  /// symbols and the persisted-query identity).
  final String name;

  /// Query, mutation or subscription.
  final GraphqlDocumentKind kind;

  /// The declared variables, in source order.
  final List<GraphqlVariableNode> variables;

  /// The root selection set.
  final GraphqlSelectionSet selection;

  /// Directives on the operation definition, in source order
  /// (`query Q @cached(ttl: 60) { ... }`).
  final List<String> directives;
}

/// One declared variable: `$id: ID! = "1"`.
final class GraphqlVariableNode {
  const GraphqlVariableNode({
    required this.name,
    required this.type,
    this.defaultValue,
    this.directives = const [],
  });

  /// The variable name without its `$`.
  final String name;

  /// The GraphQL type reference text (`ID`, `[ProductInput!]!`).
  final String type;

  /// The GraphQL literal default, printed verbatim, when declared.
  final String? defaultValue;

  /// Directives recorded on the variable definition. Variable definitions
  /// do not carry directives in GraphQL, so the printer omits them; the
  /// parser still records any it encounters.
  final List<String> directives;
}

/// One fragment definition: `fragment Name on Type { … }`.
final class GraphqlFragmentNode {
  const GraphqlFragmentNode({
    required this.name,
    required this.onType,
    required this.selection,
    this.directives = const [],
  });

  /// The fragment name.
  final String name;

  /// The type condition.
  final String onType;

  /// The fragment's selection set.
  final GraphqlSelectionSet selection;

  /// Directives on the fragment definition, in source order
  /// (`fragment F on Product @deprecated`).
  final List<String> directives;
}

/// A `{ … }` selection set.
final class GraphqlSelectionSet {
  const GraphqlSelectionSet(this.selections);

  /// The selections, in source order.
  final List<GraphqlSelectionNode> selections;
}

/// One selection: a field, a fragment spread or an inline fragment.
sealed class GraphqlSelectionNode {
  const GraphqlSelectionNode();
}

/// A field selection: `alias: name(args) @directive { … }`.
final class GraphqlFieldNode extends GraphqlSelectionNode {
  const GraphqlFieldNode({
    required this.name,
    this.alias,
    this.arguments = const {},
    this.directives = const [],
    this.selection,
  });

  /// The schema field name.
  final String name;

  /// The response alias, when the selection renames the field.
  final String? alias;

  /// Argument name → GraphQL literal text, in source order.
  final Map<String, String> arguments;

  /// Directives printed after the arguments (`@include(if: $x)`).
  final List<String> directives;

  /// The nested selection set, absent for leaf fields.
  final GraphqlSelectionSet? selection;

  /// The key this field takes in the response object.
  String get responseKey => alias ?? name;
}

/// A `...Name` fragment spread.
final class GraphqlFragmentSpreadNode extends GraphqlSelectionNode {
  const GraphqlFragmentSpreadNode(this.name, {this.directives = const []});

  /// The fragment name.
  final String name;

  /// Directives on the spread, in source order (`...Frag @include(if: $x)`).
  final List<String> directives;
}

/// An inline fragment: `... on Type { … }`.
final class GraphqlInlineFragmentNode extends GraphqlSelectionNode {
  const GraphqlInlineFragmentNode({
    required this.onType,
    required this.selection,
    this.directives = const [],
  });

  /// The type condition.
  final String onType;

  /// The inline selection set.
  final GraphqlSelectionSet selection;

  /// Directives on the inline fragment, in source order
  /// (`... on Product @include(if: $x)` or `... @skip(if: $x)`).
  final List<String> directives;
}

/// Raised for every malformed document or unresolved fragment.
class GraphqlDocumentError implements Exception {
  GraphqlDocumentError(this.message);

  /// What is wrong and where.
  final String message;

  @override
  String toString() => 'GraphqlDocumentError: $message';
}

/// Parses GraphQL executable documents (operations and fragments).
///
/// The accepted grammar is the executable subset of the GraphQL spec:
/// operation definitions with variable declarations, field selections with
/// arguments and directives, fragment spreads, inline fragments and all
/// standard value literals. Type-system definitions are not executable and
/// are rejected by name.
abstract final class GraphqlDocumentParser {
  /// Parses [source] into a [GraphqlDocument].
  ///
  /// Throws [GraphqlDocumentError] naming the line for a malformed document.
  static GraphqlDocument parse(String source) {
    final reader = _DocumentReader(_tokenize(source));
    return reader.parse();
  }
}

/// Splits [source] into tokens, dropping whitespace, commas and comments.
///
/// A number token is validated against the GraphQL number grammar (Spec
/// §2.5) and a malformed literal (`-`, `1..2`, `1.`, `1e`, `01`, …) throws a
/// [FormatException] instead of being accepted as a number.
final _graphQLNumber = RegExp(
  r'^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?$',
);
