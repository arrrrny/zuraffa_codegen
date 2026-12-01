/// The typed AST a DDA scan produces: one node per annotated declaration.
///
/// The DDA compiler never reflects and never re-parses source text downstream;
/// [AstScanner] turns a Dart compilation unit into these immutable nodes, and
/// every later stage (dispatch, emission, commit) consumes only this model.
library;

/// The kind of declaration a [DecoratorAST] node describes.
enum DecoratorKind { classDeclaration, function, method }

/// One decorator (`@Repository`, `@ZfaRoute(path: …)`, …) on a declaration.
///
/// [arguments] holds the annotation's named arguments by source name; the
/// positional argument, when present, is stored under [positionalKey].
class DecoratorAnnotation {
  const DecoratorAnnotation({required this.name, this.arguments = const {}});

  /// The key the single positional argument is stored under.
  static const String positionalKey = 'positional';

  /// The decorator's simple name, without the leading `@`.
  final String name;

  /// Named (and positional) arguments the decorator carried.
  final Map<String, Object?> arguments;

  /// The positional argument, or null when the decorator had none.
  Object? get positional => arguments[positionalKey];
}

/// One field of an annotated class, as the scanner read it.
class DecoratorField {
  const DecoratorField({required this.name, required this.type});

  /// The field's source name.
  final String name;

  /// The field's declared type, as source text (e.g. `String`, `List<int>`).
  final String type;
}

/// One annotated declaration: its name, kind, fields and decorators.
class DecoratorAST {
  const DecoratorAST({
    required this.name,
    required this.decorators,
    this.fields = const [],
    this.kind = DecoratorKind.classDeclaration,
  });

  /// The annotated declaration's source name.
  final String name;

  /// Every decorator on the declaration, in source order.
  final List<DecoratorAnnotation> decorators;

  /// The declaration's fields, in source order (empty for non-classes).
  final List<DecoratorField> fields;

  /// What kind of declaration this is.
  final DecoratorKind kind;

  /// Every decorator name, in source order.
  Iterable<String> get annotationNames => decorators.map((d) => d.name);

  /// Whether [name] decorates this declaration.
  bool hasAnnotation(String name) => annotationNames.contains(name);

  /// The decorator named [name], or null when absent.
  DecoratorAnnotation? annotation(String name) {
    for (final decorator in decorators) {
      if (decorator.name == name) return decorator;
    }
    return null;
  }
}
