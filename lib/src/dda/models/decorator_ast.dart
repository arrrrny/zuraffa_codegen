/// The typed AST a DDA scan produces: one node per annotated declaration.
///
/// The DDA compiler never reflects and never re-parses source text downstream;
/// [AstScanner] turns a Dart compilation unit into these immutable nodes, and
/// every later stage (dispatch, emission, commit) consumes only this model.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'decorator_ast.zorphy.dart';

/// The kind of declaration a [DecoratorAST] node describes.
enum DecoratorKind { classDeclaration, function, method }

/// One decorator (`@Repository`, `@ZfaRoute(path: …)`, …) on a declaration.
///
/// [arguments] holds the annotation's named arguments by source name and the
/// positional arguments under `positional` (the first) and `positional1`,
/// `positional2`, … (see [positionalKeyFor]), so several positionals never
/// overwrite each other.
class DecoratorAnnotation {
  const DecoratorAnnotation({required this.name, this.arguments = const {}});

  /// The base of the keys positional arguments are stored under: the i-th
  /// positional argument lives at [positionalKeyFor](i) — `positional` for
  /// the first, then `positional1`, `positional2`, … Giving each positional
  /// its own key — instead of one shared [positionalKey] — stops later
  /// positionals from overwriting earlier ones, and a NAMED argument called
  /// `positional` no longer collides with the positional slot. The first
  /// keeps the bare `positional` key so the durable policy guard (which reads
  /// that key) keeps working unchanged.
  static const String positionalKey = 'positional';

  /// The key of the [index]-th positional argument.
  static String positionalKeyFor(int index) =>
      index == 0 ? positionalKey : '$positionalKey$index';

  /// The decorator's simple name, without the leading `@`.
  final String name;

  /// Named (and positional) arguments the decorator carried.
  final Map<String, Object?> arguments;

  /// The first positional argument, or null when the decorator had none.
  Object? get positional => arguments[positionalKeyFor(0)];

  /// Every positional argument, in source order; empty when there are none.
  List<Object?> get positionals {
    final values = <Object?>[];
    for (var index = 0; ; index++) {
      final key = positionalKeyFor(index);
      if (!arguments.containsKey(key)) break;
      values.add(arguments[key]);
    }
    return values;
  }
}

/// One field of an annotated class, as the scanner read it.
@ZorphyValue()
class $DecoratorField {
  const $DecoratorField({required this.name, required this.type});

  /// The field's source name.
  final String name;

  /// The field's declared type, as source text (e.g. `String`, `List<int>`).
  final String type;
}

/// One import directive of a scanned compilation unit.
///
/// The emitter never guesses where a referenced type is declared: it resolves
/// the name against this table, so a phase type from a sibling file or a
/// foreign package imports exactly the library the source imported
/// (zuraffa_codegen#1362). [shown] / [hidden] are the directive's combinators,
/// kept because `show` narrows what the import actually contributes.
class DecoratorImport {
  const DecoratorImport({
    required this.uri,
    this.prefix,
    this.shown = const <String>[],
    this.hidden = const <String>[],
  });

  /// The URI as written in the import directive
  /// (`../phase/fetch_phase.dart`, `package:dws_contract/dws_contract.dart`).
  final String uri;

  /// The `as <prefix>` name, or null for an unprefixed import.
  final String? prefix;

  /// The names a `show` combinator keeps (empty when there is none).
  final List<String> shown;

  /// The names a `hide` combinator removes (empty when there is none).
  final List<String> hidden;

  /// Whether [name] may come from this import, combinators applied.
  bool exposes(String name) =>
      !hidden.contains(name) && (shown.isEmpty || shown.contains(name));
}

/// One annotated declaration: its name, kind, fields and decorators.
///
/// [methods] carries every method of an annotated class with its own
/// decorators and signature, so a decorator that annotates a *member*
/// (`@ZfaPhase` on a durable phase method) is read through the same analyzer
/// pass as the class-level ones. [origin] is the source path the node was
/// scanned from, when one is known: an emitter that must import the annotated
/// library resolves it against this. [imports] is that library's import table,
/// so an emitter referencing a type declared elsewhere resolves its URI
/// instead of assuming the annotated library declares everything.
class DecoratorAST {
  const DecoratorAST({
    required this.name,
    required this.decorators,
    this.fields = const [],
    this.methods = const [],
    this.kind = DecoratorKind.classDeclaration,
    this.origin,
    this.imports = const <DecoratorImport>[],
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

  /// The scanned library's import directives, in source order.
  final List<DecoratorImport> imports;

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
@ZorphyValue()
class $DecoratorParameter {
  const $DecoratorParameter({
    required this.name,
    required this.type,
    required this.position,
    this.isNamed = false,
    this.isOptional = false,
  });

  /// The parameter's source name.
  final String name;

  /// The parameter's declared type, as source text (`RefreshInput`).
  final String type;

  /// Its 0-based position in the parameter list.
  final int position;

  /// Whether the parameter is declared in a named `{...}` group.
  final bool isNamed;

  /// Whether the parameter is optional (`[...]` or a non-required named
  /// parameter).
  final bool isOptional;
}

/// One method of an annotated declaration: its signature plus its own
/// decorators.
class DecoratorMethod {
  const DecoratorMethod({
    required this.name,
    required this.returnType,
    this.parameters = const [],
    this.parameterDefaults = const <String?>[],
    this.annotations = const [],
    this.isStatic = false,
  });

  /// The method's source name.
  final String name;

  /// The declared return type, as source text
  /// (`Future<Result<Receipt, AppFailure>>`); empty when omitted.
  final String returnType;

  /// Its parameters, in source order.
  final List<DecoratorParameter> parameters;

  /// Per-parameter default values, index-aligned with [parameters]: the
  /// analyzer's default expression as source text, or null when the parameter
  /// has none. The private-method wrapper renders these so a defaulted optional
  /// is not dropped from the emitted signature (review #2255, finding 2).
  final List<String?> parameterDefaults;

  /// The decorators on this method, in source order.
  final List<DecoratorAnnotation> annotations;

  /// Whether the method is declared `static`.
  final bool isStatic;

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

/// A constructor invocation argument (`ZfaTaskRetryPolicy(maxAttempts: 3)`).
///
/// Kept structured instead of flattened to source: a consumer validates the
/// declaration through this model, then re-emits the invocation into the
/// generated code. [constructor] is the named constructor (`noRetry` in
/// `ZfaTaskRetryPolicy.noRetry()`) or null for the unnamed one; [arguments]
/// holds the invocation's arguments by source name, decoded by the same
/// fail-closed literal rules as [DecoratorAnnotation.arguments].
class DecoratorInvocation {
  const DecoratorInvocation({
    required this.name,
    this.constructor,
    this.arguments = const {},
  });

  /// The invoked type's simple name (`ZfaTaskRetryPolicy`, `Duration`).
  final String name;

  /// The named constructor, or null for the unnamed one.
  final String? constructor;

  /// The invocation's arguments by source name.
  final Map<String, Object?> arguments;

  @override
  bool operator ==(Object other) =>
      other is DecoratorInvocation &&
      other.name == name &&
      other.constructor == constructor &&
      _sameArguments(other.arguments, arguments);

  @override
  int get hashCode => Object.hash(name, constructor, _argumentsHash(arguments));

  @override
  String toString() =>
      '$name${constructor == null ? '' : '.$constructor'}($arguments)';
}

/// A bare identifier argument (`backoff: retryBackoff`), kept distinct from
/// a string so a consumer re-emits the reference, never a quoted name.
class DecoratorIdentifier {
  const DecoratorIdentifier(this.name);

  /// The identifier's source name.
  final String name;

  @override
  bool operator ==(Object other) =>
      other is DecoratorIdentifier && other.name == name;

  @override
  int get hashCode => Object.hash(DecoratorIdentifier, name);

  @override
  String toString() => name;
}

bool _sameArguments(Map<String, Object?> a, Map<String, Object?> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (!b.containsKey(entry.key) || b[entry.key] != entry.value) return false;
  }
  return true;
}

/// A hash order-insensitive like [DecoratorInvocation.==]: two argument maps
/// with the same entries in a different order are equal, so hashing them in
/// entry order would put equal values in different buckets.
int _argumentsHash(Map<String, Object?> arguments) {
  final entries = arguments.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  return Object.hashAll(entries.map((e) => Object.hash(e.key, e.value)));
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
