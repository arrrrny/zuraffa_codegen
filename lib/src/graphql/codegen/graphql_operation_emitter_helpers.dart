part of 'graphql_operation_emitter.dart';

bool _isConditionalDirective(String directive) {
  final open = directive.indexOf('(');
  final name = open < 0 ? directive.substring(1) : directive.substring(1, open);
  return name == 'include' || name == 'skip';
}

/// The first `@include`/`@skip` directive in [directives], or null when the
/// node carries none — e.g. a field made conditional by a narrower fragment
/// rather than by a directive.
String? _conditionalDirective(List<String> directives) {
  for (final d in directives) {
    if (_isConditionalDirective(d)) return d;
  }
  return null;
}

/// [directives] with [directive] appended, or [directives] unchanged when it
/// is null — tags a merged duplicate field's conditional sub-fields (#2193).
List<String> _withDirective(List<String> directives, String? directive) =>
    directive == null ? directives : [...directives, directive];

/// Whether a selection on [onType] is conditional relative to a selection
/// over [type]: it is guaranteed only when [type] is exactly [onType] or a
/// concrete type implementing [onType]; otherwise the runtime value may be a
/// different possible type and the fields are absent (#2193).
bool _isNarrowerSelection(GraphQLType type, String onType) {
  if (type.name == onType) return false;
  if (type is GraphQLObjectType && type.interfaces.contains(onType)) {
    return false;
  }
  return true;
}

/// Whether a fragment conditioned on [onType] contributes fields to a
/// selection over [type].
bool _appliesTo(GraphQLType type, String onType) {
  if (type.name == onType) return true;
  if (type is GraphQLObjectType) return type.interfaces.contains(onType);
  if (type is GraphQLInterfaceType) {
    return type.possibleTypes.contains(onType);
  }
  return false;
}

extension _GraphqlOperationEmitterFieldHelpers on GraphqlOperationEmitter {
  GraphQLField _fieldOf(GraphQLType type, String name) {
    GraphQLField? declaredOn(GraphQLType on) {
      final fields = switch (on) {
        GraphQLObjectType() => on.fields,
        GraphQLInterfaceType() => on.fields,
        _ => null,
      };
      if (fields == null) return null;
      for (final field in fields) {
        if (field.name == name) return field;
      }
      return null;
    }

    if (type is! GraphQLObjectType && type is! GraphQLInterfaceType) {
      throw ArgumentError(
        "Cannot select '$name' on ${type.name}: it is not a composite type.",
      );
    }
    final declared = declaredOn(type);
    if (declared != null) return declared;
    if (type is GraphQLInterfaceType) {
      // An inline fragment on a possible type may select a field only the
      // concrete type declares (`... on Product { title }`).
      for (final possible in type.possibleTypes) {
        final member = schema.getType(possible);
        if (member == null) continue;
        final field = declaredOn(member);
        if (field != null) return field;
      }
    }
    throw ArgumentError("The schema has no field '$name' on ${type.name}.");
  }

  /// Parses a variable's GraphQL type reference text (`[ID!]!`) against the
  /// schema.
  GraphQLType _parseTypeReference(String text) {
    var index = 0;
    GraphQLType parse() {
      final GraphQLType inner;
      if (text.startsWith('[', index)) {
        index += 1;
        inner = GraphQLListType(ofType: parse());
        if (!text.startsWith(']', index)) {
          throw ArgumentError("Malformed type reference '$text'.");
        }
        index += 1;
      } else {
        final match = RegExp(r'[_A-Za-z][_0-9A-Za-z]*')
            .matchAsPrefix(text, index);
        if (match == null) {
          throw ArgumentError("Malformed type reference '$text'.");
        }
        index = match.end;
        final name = match.group(0)!;
        inner =
            schema.getType(name) ??
            switch (name) {
              'String' => const GraphQLScalarType(name: 'String'),
              'ID' => const GraphQLScalarType(name: 'ID'),
              'Int' => const GraphQLScalarType(name: 'Int'),
              'Float' => const GraphQLScalarType(name: 'Float'),
              'Boolean' => const GraphQLScalarType(name: 'Boolean'),
              _ => throw ArgumentError(
                "The type '$name' is referenced but not in the schema.",
              ),
            };
      }
      if (text.startsWith('!', index)) {
        index += 1;
        return GraphQLNonNullType(ofType: inner);
      }
      return inner;
    }

    final result = parse();
    if (index != text.length) {
      throw ArgumentError("Malformed type reference '$text'.");
    }
    return result;
  }
}

/// One flattened field with whether its selection is conditional (the server
/// may omit it), so the emitter can unwrap a non-null schema type to a
/// nullable getter (#2193).
class _FlattenedField {
  const _FlattenedField(this.node, this.conditional);

  final GraphqlFieldNode node;
  final bool conditional;
}

/// One emitted DTO getter: its Dart name, Dart type and, when the Dart name
/// was rewritten, the GraphQL wire name it must keep.
class _Getter {
  const _Getter(this.name, this.dartType, {this.wireName});

  final String name;
  final String dartType;
  final String? wireName;
}
