/// The resolved, generator-facing shape of one capability port.
///
/// `zfa make mock:<Port>` reads an existing abstract declaration, never a
/// `@Zorphy*` archetype, into this value object: the fake emitter
/// (`FakePortEmitter`) is then a pure function of it, exactly as the entity
/// mock emitter is a pure function of `EntityDescriptor`. Reading the
/// declaration (the analyzer walk, the import resolution) lives in
/// `lib/src/make/port_spec_resolver.dart`, so a plugin never reaches for the
/// analyzer itself (AGENTS.md rule 1).
library;

import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';

/// What one port member is: a field-like getter/setter or a method.
enum PortMemberKind {
  /// A getter (`Set<HttpCapability> get capabilities;` or a bare field).
  getter,

  /// A setter paired with [getter].
  setter,

  /// A method with a parameter list.
  method,
}

/// One parameter of a port member, in declaration order.
///
/// [type] is the type exactly as the port writes it (`null` for an implicit
/// `dynamic`), so the fake reproduces the signature instead of re-inventing it.
final class PortParameterSpec {
  /// Creates a parameter spec.
  const PortParameterSpec({
    required this.name,
    this.type,
    required this.named,
    required this.required,
    this.defaultValue,
  });

  /// The parameter name.
  final String name;

  /// The declared type source, or `null` when the port omits it.
  final String? type;

  /// Whether the parameter is inside `{...}`.
  final bool named;

  /// Whether the parameter is required (positional, or `required` named).
  final bool required;

  /// The declared default value source, when the port carries one.
  final String? defaultValue;

  @override
  String toString() =>
      'PortParameterSpec($name: ${type ?? 'dynamic'}, '
      'named: $named, required: $required)';
}

/// One generic type parameter of a port member (`T`, `T extends num`).
final class PortTypeParameterSpec {
  /// Creates a type-parameter spec.
  const PortTypeParameterSpec({required this.name, this.bound});

  /// The parameter name (`T`).
  final String name;

  /// The declared bound source (`num` in `T extends num`), when any.
  final String? bound;

  @override
  String toString() => bound == null ? name : '$name extends $bound';
}

/// One member the fake must implement.
final class PortMemberSpec {
  /// Creates a member spec.
  const PortMemberSpec({
    required this.name,
    required this.kind,
    this.returnType,
    this.parameters = const <PortParameterSpec>[],
    this.typeParameters = const <PortTypeParameterSpec>[],
  });

  /// The member name (`send`, `capabilities`).
  final String name;

  /// Whether this member is a getter, setter or method.
  final PortMemberKind kind;

  /// The declared return type source (`Future<Result<X, AppFailure>>`).
  final String? returnType;

  /// The method's parameters, in declaration order.
  final List<PortParameterSpec> parameters;

  /// The method's own generic type parameters (`<T extends num>`), in
  /// declaration order.
  final List<PortTypeParameterSpec> typeParameters;

  /// Whether this member is a method (the shape a script replays).
  bool get isMethod => kind == PortMemberKind.method;

  /// Whether this member is a getter (the shape a field satisfies).
  bool get isGetter => kind == PortMemberKind.getter;

  /// Whether this member is a setter (the shape a mutable field satisfies).
  bool get isSetter => kind == PortMemberKind.setter;

  @override
  String toString() => 'PortMemberSpec($name: ${returnType ?? '?'})';
}

/// One capability port, as the fake emitter consumes it.
final class PortSpec {
  /// Creates a port spec.
  const PortSpec({
    required this.name,
    required this.libraryUri,
    required this.members,
    this.imports = const <String, String>{},
  });

  /// The port type name (`HttpTransport`).
  final String name;

  /// The `package:` URI of the library that declares it.
  final String libraryUri;

  /// The members the fake implements, in declaration order.
  final List<PortMemberSpec> members;

  /// Type name -> import URI for every type the signatures name and the port's
  /// own library does not cover. Sorted by URI at emission time.
  final Map<String, String> imports;

  /// The `snake_case` file stem (`http_transport`).
  String get snakeName => snakeCase(name);

  /// The fake class name (`FakeHttpTransport`).
  String get fakeName => 'Fake$name';

  /// The members that replay a script, in declaration order.
  Iterable<PortMemberSpec> get methods => members.where((m) => m.isMethod);

  /// The getters the fake satisfies with a field, in declaration order.
  Iterable<PortMemberSpec> get getters => members.where((m) => m.isGetter);

  /// Whether a setter exists for [getter].
  bool hasSetterFor(PortMemberSpec getter) =>
      members.any((member) => member.isSetter && member.name == getter.name);
}
