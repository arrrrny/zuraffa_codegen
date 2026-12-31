/// The vocabulary schema exporter (ZCG-010 / issue #44).
///
/// Emits a [UiNodeRegistry] as a deterministic `package:code_builder` schema
/// library: one `UiNodeDescriptor` descriptor per contract, each carrying its
/// `contractId`, `kind` and binding URIs. The output imports nothing from
/// Flutter or `nocterm` — the v8 `UiNode` AST is referenced by package URI in
/// the emitted contract, never imported by the generator (AGENTS.md rules 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../../core/builder/code_builder_factory.dart';
import '../../../core/builder/shared/spec_library.dart';
import '../../../core/generation/generation_context.dart';
import '../../../core/plugin_system/capability.dart';
import '../../../core/plugin_system/plugin_interface.dart';
import '../../../core/transaction/file_operation.dart';
import 'ui_node_registry.dart';

/// Emits the skin vocabulary schema for a [UiNodeRegistry].
/// Where the vocabulary schema is written.
const String uiVocabularySchemaPath = 'lib/src/skin/ui_vocabulary_schema.dart';

class VocabularySchemaExporter extends ZuraffaCodegenPlugin {
  /// Creates an exporter over [registry].
  VocabularySchemaExporter({required this.registry});

  /// The vocabulary authority to emit.
  final UiNodeRegistry registry;

  @override
  String get id => 'skin.vocabulary';

  @override
  String get name =>
      'Skin vocabulary schema exporter (UiNodeDescriptor descriptors)';

  @override
  Set<Capability> get provides => const {Capability.ui};

  /// The concrete `UiNodeDescriptor` descriptor root.
  Class uiNodeClass() => Class(
    (b) => b
      ..name = 'UiNodeDescriptor'
      ..modifier = ClassModifier.final$
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'contractId'
            ..type = refer('String')
            ..modifier = FieldModifier.final$,
        ),
        Field(
          (f) => f
            ..name = 'kind'
            ..type = refer('String')
            ..modifier = FieldModifier.final$,
        ),
        Field(
          (f) => f
            ..name = 'bindings'
            ..type = TypeReference(
              (t) => t
                ..symbol = 'List'
                ..types.add(refer('String')),
            )
            ..modifier = FieldModifier.final$,
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'contractId'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'kind'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'bindings'
                  ..toThis = true,
              ),
            ]),
        ),
      ),
  );

  /// One `const UiNodeDescriptor(...)` expression for [node], built entirely
  /// from `code_builder` literals — no string assembly.
  Expression nodeInstance(UiNodeContract node) =>
      refer('UiNodeDescriptor').call([
        SpecLibrary.dartStringLiteral(node.contractId),
        SpecLibrary.dartStringLiteral(node.kind),
        literalList(
          node.bindings
              .map((binding) => SpecLibrary.dartStringLiteral(binding))
              .toList(),
        ),
      ]);

  /// The `<String, UiNodeDescriptor>{...}` map literal:
  /// `contractId -> UiNodeDescriptor`.
  LiteralMapExpression vocabularyMap() => literalMap(
    {
      for (final node in registry.nodes)
        SpecLibrary.dartStringLiteral(node.contractId): nodeInstance(node),
    },
    refer('String'),
    refer('UiNodeDescriptor'),
  );

  /// Emits the schema as a standalone compilation unit.
  String emit() => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..body.addAll([
          uiNodeClass(),
          Method(
            (m) => m
              ..name = 'uiVocabulary'
              ..returns = TypeReference(
                (t) => t
                  ..symbol = 'Map'
                  ..types.addAll([refer('String'), refer('UiNodeDescriptor')]),
              )
              ..body = vocabularyMap().code,
          ),
        ]),
    ),
  );

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    // The path and the emitted source are named before the plan is built: a
    // nested call in an argument position is a mutation surface the `arg` rules
    // rewrite without changing what the plan contains, which is a survivor no
    // assertion can kill. Named locals make every value the plan carries
    // observable.
    const path = uiVocabularySchemaPath;
    final content = emit();
    return GenerationPlan(
      operations: [FileOperation.create(path: path, content: content)],
    );
  }
}
