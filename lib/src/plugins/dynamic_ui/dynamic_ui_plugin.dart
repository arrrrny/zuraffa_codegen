/// The dynamic-UI emitter (zuraffa_codegen#637).
///
/// One declarative [DynamicUiSpec] becomes two presentation artifacts:
///
///  * the `zuraffa_ui` v8 `UiScreenDocument` JSON screen, every node carrying
///    a deterministic `contractId`; and
///  * a Dart codec registry mapping each `contractId` to its `nodeType`, so a
///    renderer or test can resolve a node without parsing the document again.
///
/// The JSON is data, not code; the registry is 100% `package:code_builder`
/// emission like every other Dart artifact of this package.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';
import 'dynamic_ui_spec.dart';

/// Emits the dynamic-UI screen document and its codec registry.
class DynamicUiPlugin extends ZuraffaCodegenPlugin {
  /// Creates a dynamic-UI plugin.
  ///
  /// Without a [spec] it is the registry's catalog-only entry and [plan]
  /// emits nothing.
  DynamicUiPlugin({this.spec});

  /// The screen this plugin emits.
  final DynamicUiSpec? spec;

  @override
  String get id => 'dynamic_ui';

  @override
  String get name =>
      'Dynamic UI plugin (UiScreenDocument JSON + codec registry)';

  @override
  Set<Capability> get provides => const {};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final target = spec;
    if (target == null) return const GenerationPlan();
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: target.screenPath,
          content: target.screenJson(),
        ),
        FileOperation.create(
          path: target.registryPath,
          content: emitCodecRegistry(target),
        ),
      ],
    );
  }

  /// The codec registry: `contractId → nodeType`, plus the document identity.
  String emitCodecRegistry(DynamicUiSpec spec) {
    final codecs = spec.codecs();
    final source = CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..body.add(
            Class(
              (c) => c
                ..name = spec.registryClass
                ..modifier = ClassModifier.final$
                ..docs.add(
                  '///\n'
                  '/// The `contractId → nodeType` registry for '
                  '`${spec.screenId}`.',
                )
                ..constructors.add(
                  Constructor(
                    (x) => x
                      ..name = '_'
                      ..constant = true,
                  ),
                )
                ..fields.addAll([
                  Field(
                    (f) => f
                      ..name = 'schemaVersion'
                      ..static = true
                      ..modifier = FieldModifier.constant
                      ..type = refer('int')
                      ..assignment = literalNum(spec.schemaVersion).code,
                  ),
                  Field(
                    (f) => f
                      ..name = 'screenId'
                      ..static = true
                      ..modifier = FieldModifier.constant
                      ..type = refer('String')
                      ..assignment = literalString(
                        spec.screenId,
                        raw: true,
                      ).code,
                  ),
                  Field(
                    (f) => f
                      ..name = 'codecs'
                      ..static = true
                      ..modifier = FieldModifier.constant
                      ..type = refer('Map<String, String>')
                      ..assignment = literalMap(
                        {
                          for (final entry in codecs.entries)
                            literalString(entry.key, raw: true): literalString(
                              entry.value,
                              raw: true,
                            ),
                        },
                        refer('String'),
                        refer('String'),
                      ).code,
                  ),
                ])
                ..methods.add(
                  Method(
                    (m) => m
                      ..name = 'contractIds'
                      ..static = true
                      ..type = MethodType.getter
                      ..returns = refer('Set<String>')
                      ..body = const Code('return codecs.keys.toSet();'),
                  ),
                ),
            ),
          ),
      ),
    );

    return '$generatedFileHeader\n\n$source';
  }
}
