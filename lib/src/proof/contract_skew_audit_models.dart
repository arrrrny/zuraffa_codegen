/// The static zorphy model index behind the `ZFA008` contract-skew audit,
/// kept in a part of `contract_skew_audit.dart` so the audit stays under the
/// module ceiling.
part of 'contract_skew_audit.dart';

/// The static shape of the app's zorphy models: `@ZorphyEntity` principal
/// types and their fields, plus every `@ZorphyState` field — per model and
/// as the union the flat `domain:` pointers are checked against.
final class _ModelIndex {
  const _ModelIndex({
    required this.entities,
    required this.stateFields,
    required this.stateFieldsByModel,
  });

  /// Entity type name → its declared field names.
  final Map<String, Set<String>> entities;

  /// Every field name declared by a `@ZorphyState` class in the tree.
  ///
  /// A `domain:` binding is a flat JSON Pointer into one domain root and the
  /// URI carries no state qualifier, so the union is the sound set to check a
  /// root-segment field against. The per-model map keeps each state's own
  /// fields so a scheme that names the state can scope to it exactly.
  final Set<String> stateFields;

  /// `@ZorphyState` class name → its declared field names.
  final Map<String, Set<String>> stateFieldsByModel;

  static _ModelIndex scan(String root) {
    final entities = <String, Set<String>>{};
    final stateFields = <String>{};
    final stateFieldsByModel = <String, Set<String>>{};
    final lib = Directory(p.join(root, 'lib'));
    if (lib.existsSync()) {
      final files =
          lib
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (file) =>
                    file.path.endsWith('.dart') &&
                    !ContractSkewAudit._generatedPart.hasMatch(file.path),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final unit = parseString(
          content: file.readAsStringSync(),
          path: file.path,
          throwIfDiagnostics: false,
        ).unit;
        for (final declaration
            in unit.declarations.whereType<ClassDeclaration>()) {
          final isEntity = _hasAnnotation(declaration, 'ZorphyEntity');
          final isState = _hasAnnotation(declaration, 'ZorphyState');
          if (!isEntity && !isState) continue;
          final name = declaration.namePart.typeName.lexeme.replaceFirst(
            RegExp(r'^\$'),
            '',
          );
          final fields = _fieldsOf(declaration);
          if (isEntity) {
            (entities[name] ??= <String>{}).addAll(fields);
          }
          if (isState) {
            (stateFieldsByModel[name] ??= <String>{}).addAll(fields);
            stateFields.addAll(fields);
          }
        }
      }
    }
    return _ModelIndex(
      entities: entities,
      stateFields: stateFields,
      stateFieldsByModel: stateFieldsByModel,
    );
  }

  static bool _hasAnnotation(ClassDeclaration declaration, String name) =>
      declaration.metadata.any((annotation) {
        final written = annotation.name.toString();
        return written == name || written.endsWith('.$name');
      });

  static Set<String> _fieldsOf(ClassDeclaration declaration) {
    final fields = <String>{};
    for (final member in declaration.body.members) {
      if (member is FieldDeclaration) {
        for (final variable in member.fields.variables) {
          fields.add(variable.name.lexeme);
        }
      } else if (member is MethodDeclaration && member.isGetter) {
        fields.add(member.name.lexeme);
      }
    }
    return fields;
  }
}
