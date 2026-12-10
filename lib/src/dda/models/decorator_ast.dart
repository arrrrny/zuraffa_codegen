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
///
/// [methods] carries every method of an annotated class with its own
/// decorators and signature, so a decorator that annotates a *member*
/// (`@ZfaPhase` on a durable phase method) is read through the same analyzer
/// pass as the class-level ones. [origin] is the source path the node was
/// scanned from, when one is known: an emitter that must import the annotated
/// library resolves it against this.
class DecoratorAST {
  const DecoratorAST({
    required this.name,
    required this.decorators,
    this.fields = const [],
    this.methods = const [],
    this.kind = DecoratorKind.classDeclaration,
    this.origin,
  });

  /// The annotated declaration's source name.
  final String name;

  /// Every decorator on the declaration, in source order.
  final List<DecoratorAnnotation> decorators;

  /// The declaration's fields, in source order (empty for non-classes).
  final List<DecoratorField> fields;

  /// The declaration's methods, in source order, each with its own decorators
  /// and signature (empty for non-classes).
  final List<DecoratorMethod> methods;

  /// What kind of declaration this is.
  final DecoratorKind kind;

  /// The source path this node was scanned from, or null for an in-memory
  /// scan. Paths are as the caller spelled them (repo-relative in a pipeline).
  final String? origin;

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

  /// The method named [name], or null when the declaration has none.
  DecoratorMethod? method(String name) {
    for (final method in methods) {
      if (method.name == name) return method;
    }
    return null;
  }
}

/// One parameter of a [DecoratorMethod], as the scanner read it.
class DecoratorParameter {
  const DecoratorParameter({
    required this.name,
    required this.type,
    required this.position,
  });

  /// The parameter's source name.
  final String name;

  /// The parameter's declared type, as source text (`RefreshInput`).
  final String type;

  /// Its 0-based position in the parameter list.
  final int position;
}

/// One method of an annotated declaration: its signature plus its own
/// decorators.
class DecoratorMethod {
  const DecoratorMethod({
    required this.name,
    required this.returnType,
    this.parameters = const [],
    this.annotations = const [],
  });

  /// The method's source name.
  final String name;

  /// The declared return type, as source text
  /// (`Future<Result<Receipt, AppFailure>>`); empty when omitted.
  final String returnType;

  /// Its parameters, in source order.
  final List<DecoratorParameter> parameters;

  /// The decorators on this method, in source order.
  final List<DecoratorAnnotation> annotations;

  /// Whether [name] decorates this method.
  bool hasAnnotation(String name) =>
      annotations.any((annotation) => annotation.name == name);

  /// The decorator named [name], or null when absent.
  DecoratorAnnotation? annotation(String name) {
    for (final annotation in annotations) {
      if (annotation.name == name) return annotation;
    }
    return null;
  }
}

/// A symbol literal argument (`#sellerId`), kept distinct from a string so a
/// consumer never mistakes `#sellerId` for `'sellerId'`.
class DecoratorSymbol {
  const DecoratorSymbol(this.name);

  /// The symbol's source name, without the leading `#`.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is DecoratorSymbol && other.name == name;

  @override
  int get hashCode => Object.hash(DecoratorSymbol, name);

  @override
  String toString() => '#$name';
}
