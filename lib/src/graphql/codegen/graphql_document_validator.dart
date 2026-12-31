import '../document/graphql_document.dart';
import '../types/graphql_type.dart';

/// Validates executable documents against the schema before anything is
/// emitted: the two GraphQL validation rules a slice generator can break
/// silently — a spread on a type the schema does not declare (KnownTypeNames),
/// and a spread impossible on its parent (PossibleTypeSpreads: a union member
/// or an interface a member implements).
///
/// Every violation is collected and thrown as one [ArgumentError] (all of
/// them, never just the first), so a consumer sees every bad operation in a
/// single run — the same fail-fast shape as the generator's `customFields`
/// check. Fragment spreads are followed with a visited set, so fragment
/// cycles cannot loop.
final class GraphqlDocumentValidator {
  const GraphqlDocumentValidator({required this.schema});

  /// The schema the documents are validated against.
  final GraphQLSchema schema;

  /// Throws [ArgumentError] naming every violation in [document], joined by
  /// `'; '`.
  void validate(GraphqlDocument document) {
    final violations = _violations(document);
    if (violations.isNotEmpty) throw ArgumentError(violations.join('; '));
  }

  /// Throws one [ArgumentError] joining every violation across [documents],
  /// so a consumer sees every bad document in a single run.
  void validateAll(List<GraphqlDocument> documents) {
    final all = <String>[];
    for (final document in documents) {
      all.addAll(_violations(document));
    }
    if (all.isNotEmpty) throw ArgumentError(all.join('; '));
  }

  List<String> _violations(GraphqlDocument document) {
    final violations = <String>[];

    // KnownTypeNames: every fragment definition's type condition and every
    // inline fragment's type condition — reachable or not — must exist in the
    // schema. An unknown type is reported once per occurrence.
    for (final fragment in document.fragments.values) {
      if (schema.getType(fragment.onType) == null) {
        violations.add(
          "document '${fragment.name}' spreads unknown type "
          '"${fragment.onType}"',
        );
      }
      _collectInlineFragments(fragment.selection, fragment.name, violations);
    }
    for (final operation in document.operations) {
      _collectInlineFragments(operation.selection, operation.name, violations);
    }

    // PossibleTypeSpreads: walk every fragment body once in its own definition
    // context, then every operation root, checking each spread site against
    // its parent. Fragment bodies are walked exactly once (the [walkedFragments]
    // set), which keeps cycles and shared fragments from being re-walked or
    // double-reported.
    final walkedFragments = <String>{};
    for (final fragment in document.fragments.values) {
      if (schema.getType(fragment.onType) == null) continue; // reported above
      if (!walkedFragments.add(fragment.name)) continue;
      _walkSelection(
        fragment.selection,
        fragment.onType,
        fragment.name,
        document,
        walkedFragments,
        violations,
      );
    }
    for (final operation in document.operations) {
      final root = _rootTypeName(operation);
      if (root == null) continue; // schema declares no such root
      _walkSelection(
        operation.selection,
        root,
        operation.name,
        document,
        walkedFragments,
        violations,
      );
    }

    return violations;
  }

  /// Records the type condition of every inline fragment under [set] that the
  /// schema does not declare, attributed to [label]. Fragment spreads are not
  /// recursed into: their bodies are validated from their definitions.
  void _collectInlineFragments(
    GraphqlSelectionSet set,
    String label,
    List<String> violations,
  ) {
    for (final selection in set.selections) {
      if (selection is GraphqlFieldNode) {
        final nested = selection.selection;
        if (nested != null) {
          _collectInlineFragments(nested, label, violations);
        }
      } else if (selection is GraphqlInlineFragmentNode) {
        if (schema.getType(selection.onType) == null) {
          violations.add(
            "document '$label' spreads unknown type \"${selection.onType}\"",
          );
        }
        _collectInlineFragments(selection.selection, label, violations);
      }
      // GraphqlFragmentSpreadNode: covered via the fragment definitions.
    }
  }

  String? _rootTypeName(GraphqlOperationNode operation) =>
      switch (operation.kind) {
        GraphqlDocumentKind.query => schema.queryTypeName,
        GraphqlDocumentKind.mutation => schema.mutationTypeName,
        GraphqlDocumentKind.subscription => schema.subscriptionTypeName,
      };

  /// Walks [set] with [parentName] as the enclosing type, checking every
  /// fragment/inline-fragment spread is possible on [parentName] and descending
  /// into fields and fragment bodies. [label] names the operation or fragment
  /// the walk started in, for error messages. [walkedFragments] marks bodies
  /// already walked in their own definition context.
  void _walkSelection(
    GraphqlSelectionSet set,
    String parentName,
    String label,
    GraphqlDocument document,
    Set<String> walkedFragments,
    List<String> violations,
  ) {
    final parentType = schema.getType(parentName);
    if (parentType == null) return; // unknown root/onType: reported above
    for (final selection in set.selections) {
      if (selection is GraphqlFieldNode) {
        final nested = selection.selection;
        if (nested == null) continue; // leaf
        final fieldType = _fieldOfType(parentType, selection.name);
        if (fieldType == null) continue; // unresolved field: out of scope
        _walkSelection(
          nested,
          fieldType.type.innerType.name,
          label,
          document,
          walkedFragments,
          violations,
        );
      } else if (selection is GraphqlInlineFragmentNode) {
        _checkSpread(label, parentName, selection.onType, violations);
        _walkSelection(
          selection.selection,
          selection.onType,
          label,
          document,
          walkedFragments,
          violations,
        );
      } else if (selection is GraphqlFragmentSpreadNode) {
        final fragment = document.fragments[selection.name];
        if (fragment == null) continue; // dangling spread: out of scope
        _checkSpread(label, parentName, fragment.onType, violations);
        if (walkedFragments.add(selection.name)) {
          _walkSelection(
            fragment.selection,
            fragment.onType,
            fragment.name,
            document,
            walkedFragments,
            violations,
          );
        }
      }
    }
  }

  /// Records a violation unless [onType] is a legal type condition on
  /// [parentName]. An unknown [onType] is reported by the KnownTypeNames pass
  /// and not double-counted here.
  void _checkSpread(
    String label,
    String parentName,
    String onType,
    List<String> violations,
  ) {
    final onTypeType = schema.getType(onType);
    if (onTypeType == null) return; // KnownTypeNames reports it
    final parentType = schema.getType(parentName);
    if (parentType == null) return;
    if (_allowedSpreadTypes(parentType).contains(onType)) return;
    violations.add(
      "document '$label': '... on $onType' cannot be spread on "
      "'$parentName' (${_spreadMembers(parentType)})",
    );
  }

  /// The type names [parentType] legally allows as an inline-fragment or
  /// fragment-spread type condition: the parent itself, the interfaces an
  /// object implements, the members of a union the parent belongs to, or —
  /// for a union parent — its members plus the interfaces any member
  /// implements.
  Set<String> _allowedSpreadTypes(GraphQLType parentType) {
    final allowed = <String>{parentType.name};
    switch (parentType) {
      case GraphQLUnionType(:final possibleTypes):
        allowed.addAll(possibleTypes);
        for (final member in possibleTypes) {
          final memberType = schema.getType(member);
          if (memberType is GraphQLObjectType) {
            allowed.addAll(memberType.interfaces);
          }
        }
      case GraphQLObjectType(:final interfaces):
        allowed.addAll(interfaces);
        _addUnionMembers(parentType.name, allowed);
      case GraphQLInterfaceType():
        // An interface parent also allows any object that implements it (the
        // GraphQL spec's PossibleTypeSpreads: `... on ConcreteObject` on an
        // interface is legal when the object implements it — the vendure
        // UrlEndpoint spreads `... on ProductUrlTemplate` on `UrlTemplate`).
        allowed.addAll(_implementingObjects(parentType.name));
        _addUnionMembers(parentType.name, allowed);
      case _:
        break;
    }
    return allowed;
  }

  void _addUnionMembers(String typeName, Set<String> allowed) {
    for (final union in schema.getUnionTypes()) {
      if (union.possibleTypes.contains(typeName)) {
        allowed.addAll(union.possibleTypes);
      }
    }
  }

  /// The object type names in the schema that implement [interfaceName].
  Set<String> _implementingObjects(String interfaceName) {
    return {
      for (final type in schema.types.values)
        if (type is GraphQLObjectType &&
            type.interfaces.contains(interfaceName))
          type.name,
    };
  }

  /// The members listed in an impossible-spread message: a union's members, or
  /// an object's implemented interfaces (unions it belongs to are reported via
  /// [AllowedSpreadTypes]'s parent itself for the message's purpose).
  String _spreadMembers(GraphQLType parentType) {
    final implementers = _implementingObjects(parentType.name).join(', ');
    return switch (parentType) {
      GraphQLUnionType(:final possibleTypes) => possibleTypes.join(', '),
      GraphQLObjectType(:final interfaces) =>
        interfaces.isEmpty ? 'none' : interfaces.join(', '),
      GraphQLInterfaceType() => implementers.isEmpty ? 'none' : implementers,
      _ => parentType.name,
    };
  }

  /// The field [name] on an object/interface [parentType], or `null` when the
  /// parent is not an object/interface or declares no such field.
  GraphQLField? _fieldOfType(GraphQLType parentType, String name) {
    final fields = switch (parentType) {
      GraphQLObjectType(:final fields) ||
      GraphQLInterfaceType(:final fields) => fields,
      _ => null,
    };
    if (fields == null) return null;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
