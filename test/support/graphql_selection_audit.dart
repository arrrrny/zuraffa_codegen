import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_entity_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/document/graphql_document.dart';
import 'package:zuraffa_codegen/src/graphql/mapping/type_mapper.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

/// Every field of an entity that [document] selects but does not select on the
/// wire, as `<Entity>.<wireField>`.
///
/// A field is required when the contract the generator emits declares it
/// non-nullable: zorphy's `fromWire` codec then rejects a response that omits
/// it, which is exactly the live failure zuraffa_codegen#1153 reports. The
/// contract is the generator's own output, so the audit goes red when a
/// document cannot decode against the entity model it feeds.
List<String> missingRequiredSelections({
  required GraphQLSchema schema,
  required GraphqlDocument document,
}) {
  final emitter = GraphqlEntityEmitter(typeMapper: TypeMapper());
  final missing = <String>[];

  void walk(
    GraphQLType type,
    GraphqlSelectionSet selection, {
    bool isOperationRoot = false,
  }) {
    if (type is! GraphQLObjectType && type is! GraphQLInterfaceType) return;
    final fields = _flattenFields(type, selection, document.fragments);
    final selected = {for (final field in fields) field.name};
    if (!isOperationRoot) {
      final contract = emitter
          .emitObject(type, partName: '${type.name}.zorphy.dart')
          .body
          .whereType<Class>()
          .single;
      final wireByGetter = {
        for (final field in _fieldsOf(type))
          TypeMapper.fieldName(field.name): field.name,
      };
      for (final getter in contract.methods) {
        if (getter.returns!.symbol!.endsWith('?')) continue;
        final wire = wireByGetter[getter.name];
        if (wire == null) continue;
        if (!selected.contains(wire)) missing.add('${type.name}.$wire');
      }
    }
    for (final field in fields) {
      final nested = field.selection;
      if (nested == null) continue;
      final inner = _fieldOf(schema, type, field.name)?.type.innerType;
      switch (inner) {
        case GraphQLObjectType():
          walk(inner, nested);
        case GraphQLInterfaceType():
          walk(inner, nested);
        default:
          break;
      }
    }
  }

  for (final operation in document.operations) {
    final root = switch (operation.kind) {
      GraphqlDocumentKind.query => schema.getQueryType(),
      GraphqlDocumentKind.mutation => schema.getMutationType(),
      GraphqlDocumentKind.subscription => schema.getSubscriptionType(),
    };
    if (root != null) walk(root, operation.selection, isOperationRoot: true);
  }
  return missing;
}

List<GraphQLField> _fieldsOf(GraphQLType type) => switch (type) {
  GraphQLObjectType() => type.fields,
  GraphQLInterfaceType() => type.fields,
  _ => const [],
};

GraphQLField? _fieldOf(GraphQLSchema schema, GraphQLType type, String name) {
  for (final field in _fieldsOf(type)) {
    if (field.name == name) return field;
  }
  if (type is GraphQLInterfaceType) {
    for (final possible in type.possibleTypes) {
      final member = schema.getType(possible);
      if (member == null) continue;
      for (final field in _fieldsOf(member)) {
        if (field.name == name) return field;
      }
    }
  }
  return null;
}

/// Flattens fragment spreads and inline fragments into the field list that
/// applies to [type], merged by response key (the operation emitter's rule).
List<GraphqlFieldNode> _flattenFields(
  GraphQLType type,
  GraphqlSelectionSet selection,
  Map<String, GraphqlFragmentNode> fragments,
) {
  final byKey = <String, GraphqlFieldNode>{};
  void collect(GraphqlSelectionSet set) {
    for (final node in set.selections) {
      switch (node) {
        case GraphqlFieldNode():
          final prior = byKey[node.responseKey];
          if (prior == null) {
            byKey[node.responseKey] = node;
          } else if (prior.selection != null && node.selection != null) {
            byKey[node.responseKey] = GraphqlFieldNode(
              name: prior.name,
              alias: prior.alias,
              arguments: prior.arguments,
              directives: prior.directives,
              selection: GraphqlSelectionSet([
                ...prior.selection!.selections,
                ...node.selection!.selections,
              ]),
            );
          } else if (prior.selection == null) {
            byKey[node.responseKey] = node;
          }
        case GraphqlFragmentSpreadNode():
          final fragment = fragments[node.name];
          if (fragment != null && _appliesTo(type, fragment.onType)) {
            collect(fragment.selection);
          }
        case GraphqlInlineFragmentNode():
          if (node.onType.isEmpty || _appliesTo(type, node.onType)) {
            collect(node.selection);
          }
      }
    }
  }

  collect(selection);
  return byKey.values.toList();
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
