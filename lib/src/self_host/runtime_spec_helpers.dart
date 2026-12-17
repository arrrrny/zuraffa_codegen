part of 'runtime_factory.dart';

// -----------------------------------------------------------------------------
// Shared spec helpers
// -----------------------------------------------------------------------------

const String _runtimeUrl = 'package:zuraffa_core/runtime.dart';
const String _durableUrl = 'package:zuraffa_core/durable.dart';

final Directive _runtimeImport = Directive.import(_runtimeUrl);
final Directive _durableImport = Directive.import(_durableUrl);

/// A kernel reference from the runtime barrel.
Reference _zfa(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..url = _runtimeUrl
        ..types.addAll(types),
    );

/// A kernel reference from the durable barrel.
Reference _durable(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..url = _durableUrl
        ..types.addAll(types),
    );

/// A plain reference (a local type or a `dart:core` type).
Reference _type(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// A class type parameter.
Reference _typeParam(String name) => TypeReference((t) => t..symbol = name);

/// [inner] marked nullable, whichever spec kind it is.
Reference _nullable(Reference inner) {
  if (inner is TypeReference) {
    return inner.rebuild((t) => t.isNullable = true);
  }
  if (inner is FunctionType) {
    return inner.rebuild((f) => f.isNullable = true);
  }
  return TypeReference(
    (t) => t
      ..symbol = inner.symbol
      ..url = inner.url
      ..isNullable = true,
  );
}

/// A function type returning [returns] and taking [parameters].
Reference _function(Reference returns, List<Reference> parameters) =>
    FunctionType((f) {
      f.returnType = returns;
      f.requiredParameters.addAll(parameters);
    });

/// A required positional parameter.
Parameter _param(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type,
);

/// A named parameter [name] forwarded to the field of the same name.
Parameter _namedToThis(String name, {bool required = true}) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = required
    ..toThis = true,
);

/// A required named parameter [name] of [type].
Parameter _named(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type
    ..named = true
    ..required = true,
);

/// An optional named parameter [name] of [type].
Parameter _namedParam(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type
    ..named = true,
);

/// A named parameter [name] forwarded to the field of the same name, with a
/// default [value].
///
/// An initializing formal takes its type from the field it initializes, so the
/// parameter carries no annotation: writing one emits `int this.maxBytes`,
/// which `dart analyze` reports as `type_init_formals` in generated output.
Parameter _namedToThisWithDefault(String name, Code value) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..toThis = true
    ..defaultTo = value,
);

/// A named parameter [name] of [type] with a default [value].
Parameter _namedWithDefault(String name, Reference type, Code value) =>
    Parameter(
      (p) => p
        ..name = name
        ..named = true
        ..type = type
        ..defaultTo = value,
    );

/// A final field named [name] of [type].
Field _field(String name, Reference type) => Field((f) {
  f
    ..name = name
    ..type = type
    ..modifier = FieldModifier.final$;
});

/// A `late final` field named [name] of [type].
Field _lateFinalField(String name, Reference type) => Field((f) {
  f
    ..name = name
    ..type = type
    ..late = true
    ..modifier = FieldModifier.final$;
});

/// A getter named [name] returning [returns], with [body].
Method _getter(String name, Reference returns, Code body) => Method((m) {
  m
    ..name = name
    ..type = MethodType.getter
    ..returns = returns
    ..body = body;
});

/// A method named [name].
Method _method(
  String name, {
  Reference? returns,
  List<Reference> types = const [],
  List<Parameter> required = const [],
  List<Parameter> named = const [],
  Code? body,
  bool override = false,
  bool async = false,
  List<String> docs = const [],
}) => Method((m) {
  m
    ..name = name
    ..types.addAll(types)
    ..requiredParameters.addAll(required)
    ..optionalParameters.addAll(named)
    ..docs.addAll(docs);
  if (override) m.annotations.add(refer('override'));
  if (returns != null) m.returns = returns;
  if (body != null) m.body = body;
  if (async) m.modifier = MethodModifier.async;
});

/// A class named [name].
Class _class(
  String name, {
  ClassModifier? modifier,
  List<Reference> implement = const [],
  List<Constructor> constructors = const [],
  List<Field> fields = const [],
  List<Method> methods = const [],
  List<String> docs = const [],
}) => Class((b) {
  b
    ..name = name
    ..implements.addAll(implement)
    ..constructors.addAll(constructors)
    ..fields.addAll(fields)
    ..methods.addAll(methods)
    ..docs.addAll(docs);
  if (modifier != null) b.modifier = modifier;
});

/// A library with [directives] and [body].
Library _library(List<Directive> directives, List<Spec> body) => Library((b) {
  b
    ..directives.addAll(directives)
    ..body.addAll(body);
});
