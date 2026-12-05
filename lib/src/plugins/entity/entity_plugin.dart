/// The `entity` plugin: emits the v8 `@ZorphyEntity` contract and its
/// `@ZorphyIntent` command types for each requested entity.
///
/// Output is a plain annotated library under `lib/src/domain/entities/` with a
/// `part '<name>.zorphy.dart';` directive and no legacy v2 `@Zorphy()` —
/// zorphy's own build generates the part from these annotations.
///
/// The emitted archetypes follow the zorphy 3.0.3 contract (issue #122): the
/// abstract spec class carries the `$` prefix (`$Product`), declares abstract
/// getters rather than concrete fields, the library imports the annotations and
/// attaches the `.zorphy.dart` part, and every `@ZorphyIntent` states its
/// required `replaySafe` explicitly.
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

  /// Whether replaying this intent is side-effect-safe.
  ///
  /// Emitted verbatim as `@ZorphyIntent(replaySafe: <value>)` — zorphy 3.0.3
  /// declares `replaySafe` required with no default, so the spec must decide it
  /// (issue #122). Defaults to `false`: a command is a mutation, so replaying
  /// it is not assumed safe.
  final bool replaySafe;

  /// Creates an intent spec.
  const IntentSpec({
    required this.name,
    required this.fields,
    this.replaySafe = false,
  });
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
          ..name = '\$${entity.name}'
          ..abstract = true
          ..annotations.add(
            refer(
              'ZorphyEntity',
              SpecUrls.zorphyAnnotation,
            ).call([], {'principalKey': refer('#${entity.principalKey}')}),
          )
          ..methods.addAll(_getters(entity.fields)),
      ),
      for (final intent in entity.intents)
        Class(
          (b) => b
            ..name = '\$${intent.name}'
            ..abstract = true
            ..annotations.add(
              refer(
                'ZorphyIntent',
                SpecUrls.zorphyAnnotation,
              ).call([], {'replaySafe': literalBool(intent.replaySafe)}),
            )
            ..methods.addAll(_getters(intent.fields)),
        ),
    ];
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zorphyAnnotation))
        ..directives.add(
          Directive.part('${snakeCase(entity.name)}.zorphy.dart'),
        )
        ..body.addAll(classes),
    );
  }

  List<Method> _getters(List<PatternField> fields) => [
    for (final field in fields)
      Method(
        (m) => m
          ..name = field.name
          ..type = MethodType.getter
          ..returns = refer(field.type),
      ),
  ];
}
