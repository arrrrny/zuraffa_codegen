part of 'graphql_operation_emitter.dart';

extension _OperationEmitterHelpers on GraphqlOperationEmitter {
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

  List<Class> _dataClasses({
    required GraphqlOperationNode operation,
    required Map<String, GraphqlFragmentNode> fragments,
    required GraphQLType root,
    required String classBase,
    required Set<String> memberTypes,
  }) {
    final classes = <Class>[];
    void walk(
      GraphQLType type,
      GraphqlSelectionSet selection,
      String className,
    ) {
      final getters = <_Getter>[];
      final nested = <(String, GraphQLType, GraphqlSelectionSet)>[];
      for (final entry in GraphqlOperationEmitter._flattenFields(type, selection, fragments)) {
        final field = entry.node;
        final conditional = entry.conditional;
        // `__typename` is not a schema field of the typed class: a getter
        // named `__typename` makes zorphy derive a private `_$__typename`
        // named parameter, which no constructor can declare. The wire map
        // keeps it for the union discriminator, which reads it directly. An
        // unaliased `__typename` is skipped; an aliased one (`kind:
        // __typename`) is a real `String` in the response and is synthesized
        // as a non-null getter (#2193).
        if (field.name == '__typename') {
          if (field.responseKey == '__typename') continue;
          getters.add(
            _Getter(
              TypeMapper.fieldName(field.responseKey),
              // #2193: an aliased __typename behind a conditional selection
              // may be absent for a non-matching runtime type, so it is
              // nullable there; unconditional stays non-null.
              conditional ? 'String?' : 'String',
              wireName: TypeMapper.wireName(field.responseKey),
            ),
          );
          continue;
        }
        final declared = _fieldOf(type, field.name);
        final fieldType = declared.type;
        // A conditional selection may be omitted by the server, so unwrap a
        // non-null schema type to a nullable getter (#2193).
        final effectiveType = (conditional && fieldType is GraphQLNonNullType)
            ? fieldType.ofType
            : fieldType;
        final selectionSet = field.selection;
        final inner = effectiveType.innerType;
        final dartName = TypeMapper.fieldName(field.responseKey);
        final wireName = TypeMapper.wireName(field.responseKey);
        if (selectionSet == null) {
          if (inner is GraphQLObjectType ||
              inner is GraphQLInterfaceType ||
              inner is GraphQLUnionType) {
            throw ArgumentError(
              "Field '${field.name}' on ${type.name} is a composite and needs "
              'a selection set.',
            );
          }
          getters.add(
            _Getter(dartName, _dartType(effectiveType), wireName: wireName),
          );
          continue;
        }
        if (inner is GraphQLUnionType) {
          // #1983: a union root is the emitted sealed union (`<Union>`), not
          // `Object` — the DTO's fromWire then decodes it through the union's
          // `__typename` codec and the mock can seed it, with no consumer cast.
          getters.add(
            _Getter(
              dartName,
              _wrap(effectiveType, TypeMapper.className(inner.name)),
              wireName: wireName,
            ),
          );
          continue;
        }
        if (inner is GraphQLObjectType || inner is GraphQLInterfaceType) {
          final nestedName =
              '$className${TypeMapper.className(field.responseKey)}';
          getters.add(
            _Getter(
              dartName,
              _wrap(effectiveType, nestedName),
              wireName: wireName,
            ),
          );
          nested.add((nestedName, inner, selectionSet));
          continue;
        }
        throw ArgumentError(
          "Field '${field.name}' on ${type.name} is a leaf but carries a "
          'selection set.',
        );
      }
      classes.add(_valueClass(className, getters, memberTypes));
      for (final entry in nested) {
        walk(entry.$2, entry.$3, entry.$1);
      }
    }

    walk(root, operation.selection, '\$${classBase}Data');
    return classes;
  }

  /// Flattens fragment spreads and inline fragments into the field list that
  /// applies to [type], merged by response key, each tagged with whether its
  /// selection is conditional.
  ///
  /// A field is conditional when it carries an `@include`/`@skip` directive or
  /// was collected inside a fragment/inline fragment on a *narrower* type than
  /// [type] (an interface/union possible type, or a subtype), because the
  /// server may omit it — such a field must emit a nullable getter even when
  /// the schema declares it non-null (#2193).
  ///
  /// [activeFragments] tracks the spreads currently being expanded so a cycle
  /// (A spreads B, B spreads A) fails with a [FormatException] instead of
  /// recursing until [StackOverflowError].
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
