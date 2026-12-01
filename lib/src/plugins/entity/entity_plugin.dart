/// The `entity` plugin: emits the v8 `@ZorphyEntity` contract and its
/// `@ZorphyIntent` command types for each requested entity.
///
/// Output is a plain annotated library under `lib/src/domain/entities/` with no
/// `.zorphy.dart` part and no legacy v2 `@Zorphy()` — zorphy's own build
/// generates the part from these annotations.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One `@ZorphyIntent` command type declared alongside an entity.
class IntentSpec {
  /// The intent class name.
  final String name;

  /// The intent's fields.
  final List<PatternField> fields;

  /// Creates an intent spec.
  const IntentSpec({required this.name, required this.fields});
}

/// One entity to emit a contract for.
class EntitySpec {
  /// The entity class name.
  final String name;

  /// The principal-key field name (becomes `#<principalKey>`).
  final String principalKey;

  /// The entity's fields.
  final List<PatternField> fields;

  /// The command types declared with the entity.
  final List<IntentSpec> intents;

  /// Creates an entity spec.
  const EntitySpec({
    required this.name,
    required this.principalKey,
    required this.fields,
    this.intents = const [],
  });
}

/// Emits `@ZorphyEntity` contracts and `@ZorphyIntent` command types.
class EntityPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [entities].
  EntityPlugin({required this.entities});

  /// The entities to emit.
  final List<EntitySpec> entities;

  @override
  String get id => 'entity';

  @override
  String get name => 'Entity Plugin';

  @override
  Set<Capability> get provides => {Capability.entity};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final operations = <FileOperation>[
      for (final entity in entities)
        FileOperation.create(
          path:
              'lib/src/domain/entities/${snakeCase(entity.name)}/'
              '${snakeCase(entity.name)}.dart',
          content: CodeBuilderFactory.emit(_library(entity)),
        ),
    ];
    return GenerationPlan(operations: operations);
  }

  Library _library(EntitySpec entity) {
    final classes = <Spec>[
      Class(
        (b) => b
          ..name = entity.name
          ..abstract = true
          ..annotations.add(
            refer(
              'ZorphyEntity',
              SpecUrls.zorphyAnnotation,
            ).call([], {'principalKey': refer('#${entity.principalKey}')}),
          )
          ..constructors.add(_constructor(entity.fields))
          ..fields.addAll(_fields(entity.fields)),
      ),
      for (final intent in entity.intents)
        Class(
          (b) => b
            ..name = intent.name
            ..abstract = true
            ..annotations.add(
              refer('ZorphyIntent', SpecUrls.zorphyAnnotation).call([]),
            )
            ..constructors.add(_constructor(intent.fields))
            ..fields.addAll(_fields(intent.fields)),
        ),
    ];
    return Library((b) => b..body.addAll(classes));
  }

  Constructor _constructor(List<PatternField> fields) => Constructor(
    (c) => c
      ..requiredParameters.addAll([
        for (final field in fields)
          Parameter(
            (p) => p
              ..name = field.name
              ..toThis = true,
          ),
      ]),
  );

  List<Field> _fields(List<PatternField> fields) => [
    for (final field in fields)
      Field(
        (f) => f
          ..name = field.name
          ..modifier = FieldModifier.final$
          ..type = refer(field.type),
      ),
  ];
}
