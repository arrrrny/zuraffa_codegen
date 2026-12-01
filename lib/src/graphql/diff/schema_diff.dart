/// Breaking/non-breaking schema diff engine.
///
/// Compare two [GraphQLSchema]s and classify every change:
///
/// **Breaking:** removed type, removed field, changed nullability, added
/// required (non-null) field, removed enum value, changed field base type,
/// removed union member.
///
/// **Non-breaking:** added optional (nullable) field, added enum value, added
/// type, added union member.
///
/// `zfa graphql diff` maps [SchemaDiff.hasBreaking] to exit code 1, otherwise 0.
library;

import '../sdl/sdl_printer.dart';
import '../types/graphql_type.dart';

enum ChangeSeverity { breaking, nonBreaking }

enum ChangeKind {
  typeRemoved,
  fieldRemoved,
  nullabilityChanged,
  requiredFieldAdded,
  enumValueRemoved,
  fieldTypeChanged,
  unionMemberRemoved,
  unionMemberAdded,
  optionalFieldAdded,
  enumValueAdded,
  typeAdded,
  typeKindChanged,
}

/// A single detected difference between two schema versions.
class SchemaChange {
  const SchemaChange({
    required this.severity,
    required this.kind,
    required this.typeName,
    this.fieldName,
    this.detail,
  });

  /// Whether the change breaks consumers.
  final ChangeSeverity severity;

  /// What kind of change this is.
  final ChangeKind kind;

  /// The GraphQL type the change belongs to (or the added/removed type's
  /// own name).
  final String typeName;

  /// The field/enum-value/union-member name; `null` for type-level changes.
  final String? fieldName;

  /// Extra context (e.g. old → new type rendering).
  final String? detail;

  /// Human-readable description used by `zfa graphql diff`.
  String describe() {
    final where = fieldName == null ? typeName : '$typeName.$fieldName';
    final prefix = severity == ChangeSeverity.breaking
        ? '[breaking]'
        : '[non-breaking]';
    final message = switch (kind) {
      ChangeKind.typeRemoved => "Type '$typeName' was removed",
      ChangeKind.typeAdded => "Type '$typeName' was added",
      ChangeKind.fieldRemoved => "Field '$where' was removed",
      ChangeKind.requiredFieldAdded =>
        "Required field '$where' was added (${detail ?? ''})",
      ChangeKind.optionalFieldAdded =>
        "Optional field '$where' was added (${detail ?? ''})",
      ChangeKind.nullabilityChanged =>
        "Nullability of '$where' changed (${detail ?? ''})",
      ChangeKind.fieldTypeChanged =>
        "Type of '$where' changed (${detail ?? ''})",
      ChangeKind.unionMemberRemoved => "Union member '$where' was removed",
      ChangeKind.unionMemberAdded => "Union member '$where' was added",
      ChangeKind.enumValueAdded => "Enum value '$where' was added",
      ChangeKind.enumValueRemoved => "Enum value '$where' was removed",
      ChangeKind.typeKindChanged =>
        "Type '$typeName' changed kind (${detail ?? ''})",
    };
    return '$prefix $message';
  }

  @override
  String toString() => describe();
}

/// The result of diffing two schemas.
class SchemaDiff {
  const SchemaDiff(this.changes);

  /// All detected changes, in a deterministic order (per type, fields, then
  /// enums and union members, following schema declaration order).
  final List<SchemaChange> changes;

  /// Whether any breaking change exists (the exit-code input).
  bool get hasBreaking =>
      changes.any((c) => c.severity == ChangeSeverity.breaking);

  /// Only the breaking changes.
  List<SchemaChange> get breakingChanges =>
      changes.where((c) => c.severity == ChangeSeverity.breaking).toList();

  /// Only the non-breaking changes.
  List<SchemaChange> get nonBreakingChanges =>
      changes.where((c) => c.severity == ChangeSeverity.nonBreaking).toList();
}

/// Diffs two parsed schemas.
class SchemaDiffer {
  SchemaDiffer._();

  /// Diffs [oldSchema] against [newSchema].
  static SchemaDiff diff(GraphQLSchema oldSchema, GraphQLSchema newSchema) {
    final changes = <SchemaChange>[];
    final oldTypes = oldSchema.types;
    final newTypes = newSchema.types;

    for (final name in oldTypes.keys) {
      if (!newTypes.containsKey(name)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.typeRemoved,
            typeName: name,
          ),
        );
      }
    }

    for (final name in newTypes.keys) {
      if (!oldTypes.containsKey(name)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.nonBreaking,
            kind: ChangeKind.typeAdded,
            typeName: name,
          ),
        );
      }
    }

    for (final name in oldTypes.keys) {
      final newType = newTypes[name];
      if (newType == null) continue;
      _diffType(oldTypes[name]!, newType, changes);
    }

    return SchemaDiff(changes);
  }

  static void _diffType(
    GraphQLType oldType,
    GraphQLType newType,
    List<SchemaChange> changes,
  ) {
    if (oldType is GraphQLEnumType && newType is GraphQLEnumType) {
      _diffEnums(oldType, newType, changes);
    }
    if (oldType is GraphQLUnionType && newType is GraphQLUnionType) {
      _diffUnionMembers(oldType, newType, changes);
    }
    if (oldType.runtimeType != newType.runtimeType) {
      changes.add(
        SchemaChange(
          severity: ChangeSeverity.breaking,
          kind: ChangeKind.typeKindChanged,
          typeName: oldType.name,
          detail: 'was ${oldType.kind.name}, now ${newType.kind.name}',
        ),
      );
      return;
    }
    _diffFields(
      oldType.name,
      _fieldsOf(oldType),
      _fieldsOf(newType),
      changes,
    );
  }

  /// The comparable field pairs of a type: object/interface fields, or the
  /// input-object fields mapped onto the same shape.
  static List<GraphQLField> _fieldsOf(GraphQLType type) {
    if (type is GraphQLObjectType) return type.fields;
    if (type is GraphQLInterfaceType) return type.fields;
    if (type is GraphQLInputObjectType) {
      return [
        for (final input in type.inputFields)
          GraphQLField(name: input.name, type: input.type),
      ];
    }
    return const [];
  }

  static void _diffEnums(
    GraphQLEnumType oldType,
    GraphQLEnumType newType,
    List<SchemaChange> changes,
  ) {
    for (final value in oldType.values) {
      if (!newType.values.contains(value)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.enumValueRemoved,
            typeName: oldType.name,
            fieldName: value,
          ),
        );
      }
    }
    for (final value in newType.values) {
      if (!oldType.values.contains(value)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.nonBreaking,
            kind: ChangeKind.enumValueAdded,
            typeName: newType.name,
            fieldName: value,
          ),
        );
      }
    }
  }

  static void _diffUnionMembers(
    GraphQLUnionType oldType,
    GraphQLUnionType newType,
    List<SchemaChange> changes,
  ) {
    for (final member in oldType.possibleTypes) {
      if (!newType.possibleTypes.contains(member)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.unionMemberRemoved,
            typeName: oldType.name,
            fieldName: member,
          ),
        );
      }
    }
    for (final member in newType.possibleTypes) {
      if (!oldType.possibleTypes.contains(member)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.nonBreaking,
            kind: ChangeKind.unionMemberAdded,
            typeName: newType.name,
            fieldName: member,
          ),
        );
      }
    }
  }

  static void _diffFields(
    String typeName,
    List<GraphQLField> oldFields,
    List<GraphQLField> newFields,
    List<SchemaChange> changes,
  ) {
    final oldByName = {for (final f in oldFields) f.name: f};
    final newByName = {for (final f in newFields) f.name: f};

    for (final name in oldByName.keys) {
      if (!newByName.containsKey(name)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.fieldRemoved,
            typeName: typeName,
            fieldName: name,
          ),
        );
      }
    }

    for (final name in newByName.keys) {
      final field = newByName[name]!;
      final oldField = oldByName[name];

      if (oldField == null) {
        final isRequired = field.type.isNonNull;
        final rendered = SdlPrinter.renderType(field.type);
        changes.add(
          SchemaChange(
            severity: isRequired
                ? ChangeSeverity.breaking
                : ChangeSeverity.nonBreaking,
            kind: isRequired
                ? ChangeKind.requiredFieldAdded
                : ChangeKind.optionalFieldAdded,
            typeName: typeName,
            fieldName: name,
            detail: rendered,
          ),
        );
        continue;
      }

      final oldRendered = SdlPrinter.renderType(oldField.type);
      final newRendered = SdlPrinter.renderType(field.type);
      if (oldRendered == newRendered) continue;

      final detail = "was '$oldRendered', now '$newRendered'";
      if (_stripNonNull(oldField.type) == _stripNonNull(field.type)) {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.nullabilityChanged,
            typeName: typeName,
            fieldName: name,
            detail: detail,
          ),
        );
      } else {
        changes.add(
          SchemaChange(
            severity: ChangeSeverity.breaking,
            kind: ChangeKind.fieldTypeChanged,
            typeName: typeName,
            fieldName: name,
            detail: detail,
          ),
        );
      }
    }
  }

  /// Renders a type reference with every `!` marker stripped, so `Money!`
  /// and `Money` compare equal but `Money` and `Int` do not.
  static String _stripNonNull(GraphQLType type) {
    if (type is GraphQLNonNullType) return _stripNonNull(type.ofType);
    if (type is GraphQLListType) return '[${_stripNonNull(type.ofType)}]';
    return type.name;
  }
}
