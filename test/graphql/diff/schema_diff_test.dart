import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/diff/schema_diff.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

GraphQLType named(String name) => GraphQLScalarType(name: name);

GraphQLType nonNull(GraphQLType inner) => GraphQLNonNullType(ofType: inner);

GraphQLField field(String name, GraphQLType type) =>
    GraphQLField(name: name, type: type);

GraphQLSchema schema(Map<String, GraphQLType> types) =>
    GraphQLSchema(types: Map.of(types), queryTypeName: 'Query');

/// The old schema: Query{a, b, c}, Currency{USD, EUR}, plus a `Gone` type.
GraphQLSchema oldSchema() => schema({
  'Query': GraphQLObjectType(
    name: 'Query',
    fields: [
      field('a', nonNull(named('String'))),
      field('b', named('Int')),
      field('c', named('Money')),
    ],
  ),
  'Currency': const GraphQLEnumType(name: 'Currency', values: ['USD', 'EUR']),
  'Money': named('Money'),
  'Gone': GraphQLObjectType(
    name: 'Gone',
    fields: [GraphQLField(name: 'x', type: named('String'))],
  ),
});

/// The new schema: b became non-null, c changed type, d/e were added, and
/// Currency lost EUR while gaining ZAR.
GraphQLSchema newSchema() => schema({
  'Query': GraphQLObjectType(
    name: 'Query',
    fields: [
      field('a', nonNull(named('String'))),
      field('b', nonNull(named('Int'))),
      field('c', named('Money2')),
      field('d', named('String')),
    ],
  ),
  'Currency': const GraphQLEnumType(name: 'Currency', values: ['USD', 'ZAR']),
  'Money': named('Money'),
  'Added': GraphQLObjectType(
    name: 'Added',
    fields: [GraphQLField(name: 'y', type: named('Int'))],
  ),
});

void main() {
  test('identical schemas produce no changes', () {
    final diff = SchemaDiffer.diff(oldSchema(), oldSchema());
    expect(diff.changes, isEmpty);
    expect(diff.hasBreaking, isFalse);
  });

  test('classifies every change of the seeded pair', () {
    final diff = SchemaDiffer.diff(oldSchema(), newSchema());

    SchemaChange? changeFor(ChangeKind kind, [String? field]) {
      for (final c in diff.changes) {
        if (c.kind == kind && (field == null || c.fieldName == field)) {
          return c;
        }
      }
      return null;
    }

    expect(changeFor(ChangeKind.typeRemoved)!.typeName, 'Gone');
    expect(changeFor(ChangeKind.typeAdded)!.typeName, 'Added');

    final nullability = changeFor(ChangeKind.nullabilityChanged, 'b')!;
    expect(nullability.typeName, 'Query');
    expect(nullability.severity, ChangeSeverity.breaking);
    expect(nullability.detail, "was 'Int', now 'Int!'");

    final typeChange = changeFor(ChangeKind.fieldTypeChanged, 'c')!;
    expect(typeChange.severity, ChangeSeverity.breaking);
    expect(typeChange.detail, "was 'Money', now 'Money2'");

    final optional = changeFor(ChangeKind.optionalFieldAdded, 'd')!;
    expect(optional.severity, ChangeSeverity.nonBreaking);
    expect(optional.detail, 'String');

    expect(
      changeFor(ChangeKind.enumValueRemoved, 'EUR')!.severity,
      ChangeSeverity.breaking,
    );
    expect(
      changeFor(ChangeKind.enumValueAdded, 'ZAR')!.severity,
      ChangeSeverity.nonBreaking,
    );

    expect(diff.hasBreaking, isTrue);
    expect(diff.breakingChanges, isNotEmpty);
    expect(diff.nonBreakingChanges, isNotEmpty);
  });

  test('an only-nonbreaking diff has no breaking changes', () {
    final oldOnly = schema({
      'Query': GraphQLObjectType(
        name: 'Query',
        fields: [field('a', named('String'))],
      ),
    });
    final diff = SchemaDiffer.diff(
      oldOnly,
      schema({
        'Query': GraphQLObjectType(
          name: 'Query',
          fields: [field('a', named('String')), field('o', named('String'))],
        ),
      }),
    );
    expect(diff.hasBreaking, isFalse);
    expect(diff.breakingChanges, isEmpty);
    expect(diff.nonBreakingChanges, hasLength(1));
    expect(diff.nonBreakingChanges.single.kind, ChangeKind.optionalFieldAdded);
  });

  test('a required (non-null) added field breaks, a nullable one does not', () {
    final oldOnly = schema({
      'Query': GraphQLObjectType(
        name: 'Query',
        fields: [field('a', named('String'))],
      ),
    });

    final withRequired = SchemaDiffer.diff(
      oldOnly,
      schema({
        'Query': GraphQLObjectType(
          name: 'Query',
          fields: [
            field('a', named('String')),
            field('r', nonNull(named('String'))),
          ],
        ),
      }),
    );
    final required = withRequired.changes.single;
    expect(required.kind, ChangeKind.requiredFieldAdded);
    expect(required.severity, ChangeSeverity.breaking);
    expect(required.detail, 'String!');

    final withNullable = SchemaDiffer.diff(
      oldOnly,
      schema({
        'Query': GraphQLObjectType(
          name: 'Query',
          fields: [field('a', named('String')), field('o', named('String'))],
        ),
      }),
    );
    final optional = withNullable.changes.single;
    expect(optional.kind, ChangeKind.optionalFieldAdded);
    expect(optional.severity, ChangeSeverity.nonBreaking);
  });

  test('a removed field breaks', () {
    final diff = SchemaDiffer.diff(
      oldSchema(),
      schema({
        'Query': GraphQLObjectType(
          name: 'Query',
          fields: [field('a', nonNull(named('String')))],
        ),
        'Currency': const GraphQLEnumType(
          name: 'Currency',
          values: ['USD', 'EUR'],
        ),
        'Money': named('Money'),
        'Gone': GraphQLObjectType(
          name: 'Gone',
          fields: [GraphQLField(name: 'x', type: named('String'))],
        ),
      }),
    );
    final removed = diff.changes
        .where((c) => c.kind == ChangeKind.fieldRemoved)
        .toList();
    expect(removed, hasLength(2), reason: 'Query.b and Query.c were removed');
    for (final change in removed) {
      expect(change.severity, ChangeSeverity.breaking);
      expect(change.typeName, 'Query');
    }
  });

  test('describe() renders the pinned human-readable lines', () {
    const removed = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.typeRemoved,
      typeName: 'Gone',
    );
    expect(removed.describe(), "[breaking] Type 'Gone' was removed");

    const fieldRemoved = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.fieldRemoved,
      typeName: 'Query',
      fieldName: 'b',
    );
    expect(fieldRemoved.describe(), "[breaking] Field 'Query.b' was removed");

    const required = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.requiredFieldAdded,
      typeName: 'Query',
      fieldName: 'r',
      detail: 'String!',
    );
    expect(
      required.describe(),
      "[breaking] Required field 'Query.r' was added (String!)",
    );

    const optional = SchemaChange(
      severity: ChangeSeverity.nonBreaking,
      kind: ChangeKind.optionalFieldAdded,
      typeName: 'Query',
      fieldName: 'd',
      detail: 'String',
    );
    expect(
      optional.describe(),
      "[non-breaking] Optional field 'Query.d' was added (String)",
    );

    const nullability = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.nullabilityChanged,
      typeName: 'Query',
      fieldName: 'b',
      detail: "was 'Int', now 'Int!'",
    );
    expect(
      nullability.describe(),
      "[breaking] Nullability of 'Query.b' changed (was 'Int', now 'Int!')",
    );

    const typeChange = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.fieldTypeChanged,
      typeName: 'Query',
      fieldName: 'c',
      detail: "was 'Money', now 'Money2'",
    );
    expect(
      typeChange.describe(),
      "[breaking] Type of 'Query.c' changed (was 'Money', now 'Money2')",
    );

    const enumRemoved = SchemaChange(
      severity: ChangeSeverity.breaking,
      kind: ChangeKind.enumValueRemoved,
      typeName: 'Currency',
      fieldName: 'EUR',
    );
    expect(
      enumRemoved.describe(),
      "[breaking] Enum value 'Currency.EUR' was removed",
    );

    const enumAdded = SchemaChange(
      severity: ChangeSeverity.nonBreaking,
      kind: ChangeKind.enumValueAdded,
      typeName: 'Currency',
      fieldName: 'ZAR',
    );
    expect(
      enumAdded.describe(),
      "[non-breaking] Enum value 'Currency.ZAR' was added",
    );

    const added = SchemaChange(
      severity: ChangeSeverity.nonBreaking,
      kind: ChangeKind.typeAdded,
      typeName: 'Added',
    );
    expect(added.describe(), "[non-breaking] Type 'Added' was added");
  });

  test('diffing is deterministic for the same inputs', () {
    final described = SchemaDiffer.diff(
      oldSchema(),
      newSchema(),
    ).changes.map((c) => c.describe()).toList();
    final again = SchemaDiffer.diff(
      oldSchema(),
      newSchema(),
    ).changes.map((c) => c.describe()).toList();
    expect(described, again);
  });

  test('a same-name type-kind change is reported as breaking', () {
    final diff = SchemaDiffer.diff(
      schema({
        'Thing': GraphQLObjectType(
          name: 'Thing',
          fields: [field('a', named('String'))],
        ),
      }),
      schema({
        'Thing': const GraphQLEnumType(name: 'Thing', values: ['A', 'B']),
      }),
    );

    final kindChange = diff.changes.single;
    expect(kindChange.kind, ChangeKind.typeKindChanged);
    expect(kindChange.severity, ChangeSeverity.breaking);
    expect(kindChange.typeName, 'Thing');
    expect(diff.hasBreaking, isTrue);
  });

  test('input-object fields are diffed like object fields', () {
    final diff = SchemaDiffer.diff(
      schema({
        'Q': GraphQLInputObjectType(
          name: 'Q',
          inputFields: [GraphQLInputField(name: 'a', type: named('String'))],
        ),
      }),
      schema({
        'Q': GraphQLInputObjectType(
          name: 'Q',
          inputFields: [
            GraphQLInputField(name: 'a', type: nonNull(named('String'))),
          ],
        ),
      }),
    );
    expect(diff.changes.single.kind, ChangeKind.nullabilityChanged);
    expect(diff.hasBreaking, isTrue);
  });
}
