/// Generator-internal code_builder helpers for the navigation engine.
library;

import 'package:code_builder/code_builder.dart';

Reference navType(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// A Flutter reference (resolved by the widgets import).
Reference navFlutter(String symbol, [List<Reference> types = const []]) =>
    TypeReference(
      (t) => t
        ..symbol = symbol
        ..types.addAll(types),
    );

/// [inner] marked nullable, whichever spec kind it is.
Reference navNullable(Reference inner) {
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
Reference navFunction(Reference returns, List<Reference> parameters) =>
    FunctionType((f) {
      f.returnType = returns;
      f.requiredParameters.addAll(parameters);
    });

/// A required positional parameter.
Parameter navParam(String name, Reference type) => Parameter(
  (p) => p
    ..name = name
    ..type = type,
);

/// A named parameter.
Parameter navNamed(String name, Reference type, {bool required = true}) =>
    Parameter(
      (p) => p
        ..name = name
        ..type = type
        ..named = true
        ..required = required,
    );

/// A `super.key` parameter.
Parameter navKey() => Parameter(
  (p) => p
    ..name = 'key'
    ..named = true
    ..toSuper = true,
);

/// A named parameter [name] forwarded to the field of the same name.
Parameter navNamedToThis(String name, {bool required = true}) => Parameter(
  (p) => p
    ..name = name
    ..named = true
    ..required = required
    ..toThis = true,
);

/// A named parameter [name] of [type] with an inline default [value],
/// forwarded to the field of the same name.
Parameter navNamedDefault(String name, Reference type, Code value) =>
    Parameter((p) {
      p.name = name;
      p.named = true;
      // An initializing formal takes the field's own type: annotating it is a
      // compile error (`int this.count = 0`).
      p.toThis = true;
      p.defaultTo = value;
    });

/// A named parameter [name] of [type] with an inline default [value].
///
/// A nullable parameter whose default is `null` passes no [value]: the default
/// is already null, and writing it emits `String? tabId = null`, which
/// `dart analyze` reports as `avoid_init_to_null` in generated output.
Parameter navNamedValue(String name, Reference type, [Code? value]) =>
    Parameter((p) {
      p.name = name;
      p.named = true;
      p.type = type;
      if (value != null) p.defaultTo = value;
    });

/// A field named [name] of [type].
Field navField(
  String name,
  Reference type, {
  Code? assignment,
  List<String> docs = const [],
  bool finalField = true,
  bool lateField = false,
}) => Field((f) {
  f.name = name;
  f.type = type;
  if (finalField) f.modifier = FieldModifier.final$;
  if (lateField) f.late = true;
  if (assignment != null) f.assignment = assignment;
  f.docs.addAll(docs);
});

/// A getter named [name] returning [returns], with [body].
Method navGetter(
  String name,
  Reference returns,
  Code body, {
  bool override = false,
  List<String> docs = const [],
}) => Method((m) {
  m.name = name;
  m.type = MethodType.getter;
  m.returns = returns;
  m.body = body;
  if (override) m.annotations.add(refer('override'));
  m.docs.addAll(docs);
});

/// A method named [name].
Method navMethod(
  String name, {
  Reference? returns,
  List<Parameter> required = const [],
  List<Parameter> named = const [],
  Code? body,
  bool override = false,
  bool async = false,
  List<String> docs = const [],
}) => Method((m) {
  m.name = name;
  if (returns != null) m.returns = returns;
  m.requiredParameters.addAll(required);
  m.optionalParameters.addAll(named);
  if (body != null) m.body = body;
  if (async) m.modifier = MethodModifier.async;
  if (override) m.annotations.add(refer('override'));
  m.docs.addAll(docs);
});

/// A library assembled from [directives] and [body].
Library navLibrary(List<Directive> directives, List<Spec> body) => Library((b) {
  b.directives.addAll(directives);
  b.body.addAll(body);
});
