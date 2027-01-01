/// The GraphQL type model the schema pipeline is built on.
///
/// A schema read from an introspection response is normalised into these
/// types, so the SDL printer, the breaking-change differ and the Zorphy
/// emitters all read one representation. Nullability is carried by explicit
/// wrapper types ([GraphQLNonNullType], [GraphQLListType]) exactly as
/// introspection reports it — never dropped, because every difference the
/// differ reports is decided by those wrappers.
library;

/// The kind of a GraphQL type, mirroring the introspection `kind` enum.
enum GraphQLTypeKind {
  scalar,
  object,
  interface_,
  union,
  enum_,
  inputObject,
  list,
  nonNull,
}

/// Base class for every GraphQL type in the schema.
///
/// Hand-written, not a Zorphy archetype: it is the abstract base of a type
/// EXPRESSION hierarchy whose leaves derive `name`/`dartType`/`innerType` from
/// the type they wrap, so it is behavior, not state — and a wire codec cannot
/// round-trip a derivation (AGENTS.md rule 7 exempts behavior types).
abstract class GraphQLType {
  const GraphQLType({required this.name, required this.kind});

  /// The declared type name; wrappers derive theirs.
  final String name;

  /// The [GraphQLTypeKind] of this type.
  final GraphQLTypeKind kind;

  /// Whether this type is wrapped in `!`.
  bool get isNonNull => false;

  /// Whether this type is wrapped in `[]`.
  bool get isList => false;

  /// The innermost named type, unwrapped from List and NonNull.
  GraphQLType get innerType => this;

  /// The Dart type string code generation uses for this position.
  String get dartType;

  @override
  String toString() => name;
}

/// Scalar type (`String`, `Int`, `Float`, `Boolean`, `ID`, custom).
class GraphQLScalarType extends GraphQLType {
  const GraphQLScalarType({required super.name})
    : super(kind: GraphQLTypeKind.scalar);

  @override
  String get dartType {
    // Custom scalars have no fixed Dart mapping; `Object?` replaces the old
    // `dynamic` fallback (strict lints reject bare `dynamic`, and the old
    // `'$mapped?'` emitted an invalid `dynamic?` / `List<dynamic?>?`). The
    // nullability marker is carried per branch, so a custom scalar can never
    // yield a double `??`.
    final mapped = switch (name) {
      'String' || 'ID' => 'String?',
      'Int' => 'int?',
      'Float' => 'double?',
      'Boolean' => 'bool?',
      _ => 'Object?',
    };
    return mapped;
  }
}

/// Object type (`Product`, `Query`, …).
class GraphQLObjectType extends GraphQLType {
  const GraphQLObjectType({
    required super.name,
    required this.fields,
    this.interfaces = const [],
  }) : super(kind: GraphQLTypeKind.object);

  /// The object's fields, in declaration order.
  final List<GraphQLField> fields;

  /// Names of the interfaces the object implements.
  final List<String> interfaces;

  @override
  String get dartType => '$name?';
}

/// Input object type (`ProductOptions`, …).
class GraphQLInputObjectType extends GraphQLType {
  const GraphQLInputObjectType({required super.name, required this.inputFields})
    : super(kind: GraphQLTypeKind.inputObject);

  /// The input object's fields, in declaration order.
  final List<GraphQLInputField> inputFields;

  @override
  String get dartType => '$name?';
}

/// Union type (`AddItemToOrderResult`, …).
class GraphQLUnionType extends GraphQLType {
  const GraphQLUnionType({required super.name, required this.possibleTypes})
    : super(kind: GraphQLTypeKind.union);

  /// Member object type names, in declaration order.
  final List<String> possibleTypes;

  @override
  String get dartType => '$name?';
}

/// Enum type.
class GraphQLEnumType extends GraphQLType {
  const GraphQLEnumType({required super.name, required this.values})
    : super(kind: GraphQLTypeKind.enum_);

  /// Enum value names, in declaration order.
  final List<String> values;

  @override
  String get dartType => '$name?';
}

/// Interface type.
class GraphQLInterfaceType extends GraphQLType {
  const GraphQLInterfaceType({
    required super.name,
    required this.fields,
    this.possibleTypes = const [],
  }) : super(kind: GraphQLTypeKind.interface_);

  /// The interface's fields, in declaration order.
  final List<GraphQLField> fields;

  /// Implementing object type names.
  final List<String> possibleTypes;

  @override
  String get dartType => '$name?';
}

/// List wrapper type.
class GraphQLListType extends GraphQLType {
  const GraphQLListType({required this.ofType})
    : super(name: '', kind: GraphQLTypeKind.list);

  /// The wrapped element type.
  final GraphQLType ofType;

  /// Const constructors cannot derive [name] from [ofType] in the
  /// initializer, so the getter computes it.
  @override
  String get name => '[${ofType.name}]';

  @override
  bool get isList => true;

  @override
  GraphQLType get innerType => ofType.innerType;

  @override
  String get dartType => 'List<${ofType.dartType}>?';
}

/// Non-null wrapper type.
class GraphQLNonNullType extends GraphQLType {
  const GraphQLNonNullType({required this.ofType})
    : super(name: '', kind: GraphQLTypeKind.nonNull);

  /// The wrapped type.
  final GraphQLType ofType;

  @override
  String get name => '${ofType.name}!';

  @override
  bool get isNonNull => true;

  @override
  bool get isList => ofType.isList;

  @override
  GraphQLType get innerType => ofType.innerType;

  @override
  String get dartType {
    final inner = ofType.dartType;
    return inner.endsWith('?') ? inner.substring(0, inner.length - 1) : inner;
  }
}

/// Field on an object or interface type.
///
/// Hand-written because [type] is a [GraphQLType] — an abstract type-expression
/// hierarchy of derived getters, not a wireable value — so the wire codec has
/// no `GraphQLType.fromWire` to call (AGENTS.md rule 7).
class GraphQLField {
  const GraphQLField({
    required this.name,
    required this.type,
    this.args = const [],
    this.isDeprecated = false,
    this.deprecationReason,
  });

  /// The field name.
  final String name;

  /// The declared field type, wrappers included.
  final GraphQLType type;

  /// The field arguments, in declaration order.
  final List<GraphQLInputField> args;

  /// Whether the schema marks the field deprecated.
  final bool isDeprecated;

  /// The deprecation reason, when [isDeprecated].
  final String? deprecationReason;
}

/// Input field (input object members and field arguments).
///
/// Hand-written for the same reason as [GraphQLField]: its [type] is a
/// [GraphQLType], an abstract type expression the wire codec cannot encode.
class GraphQLInputField {
  const GraphQLInputField({
    required this.name,
    required this.type,
    this.defaultValue,
  });

  /// The input field name.
  final String name;

  /// The declared type, wrappers included.
  final GraphQLType type;

  /// The SDL literal of the default value, when the schema declares one.
  final Object? defaultValue;
}

/// A parsed GraphQL schema with named-type lookup.
class GraphQLSchema {
  GraphQLSchema({
    required this.types,
    this.queryTypeName,
    this.mutationTypeName,
    this.subscriptionTypeName,
  });

  /// Every named type, in declaration order.
  final Map<String, GraphQLType> types;

  /// The `Query` root type name, when the schema declares one.
  final String? queryTypeName;

  /// The `Mutation` root type name, when the schema declares one.
  final String? mutationTypeName;

  /// The `Subscription` root type name, when the schema declares one.
  final String? subscriptionTypeName;

  /// The named type called [name], or `null`.
  GraphQLType? getType(String name) => types[name];

  /// The `Query` root as an object type, or `null`.
  GraphQLObjectType? getQueryType() => _rootAsObject(queryTypeName);

  /// The `Mutation` root as an object type, or `null`.
  GraphQLObjectType? getMutationType() => _rootAsObject(mutationTypeName);

  /// The `Subscription` root as an object type, or `null`.
  GraphQLObjectType? getSubscriptionType() =>
      _rootAsObject(subscriptionTypeName);

  GraphQLObjectType? _rootAsObject(String? typeName) {
    if (typeName == null) return null;
    final type = types[typeName];
    if (type is GraphQLObjectType) return type;
    return null;
  }

  /// Every object type, in declaration order.
  List<GraphQLObjectType> getObjectTypes() => [
    for (final type in types.values)
      if (type is GraphQLObjectType) type,
  ];

  /// Every input object type, in declaration order.
  List<GraphQLInputObjectType> getInputTypes() => [
    for (final type in types.values)
      if (type is GraphQLInputObjectType) type,
  ];

  /// Every union type, in declaration order.
  List<GraphQLUnionType> getUnionTypes() => [
    for (final type in types.values)
      if (type is GraphQLUnionType) type,
  ];

  /// Every enum type, in declaration order.
  List<GraphQLEnumType> getEnumTypes() => [
    for (final type in types.values)
      if (type is GraphQLEnumType) type,
  ];
}

/// Raised when an introspection document cannot be parsed into a schema.
class SchemaParseError implements Exception {
  SchemaParseError(this.message);

  /// What is wrong with the document.
  final String message;

  @override
  String toString() => 'SchemaParseError: $message';
}
