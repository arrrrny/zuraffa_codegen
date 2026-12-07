/// The composite scaffolder (ZCG-010 / issue #44).
///
/// Emits a composite surface that composes child `contractId`s into one
/// `UiNode` tree. The scaffold is 100% `package:code_builder`, deterministic,
/// and imports nothing from Flutter or `nocterm` — the children are named by
/// their stable contract ids, resolved against the vocabulary at runtime.
library;

import 'package:code_builder/code_builder.dart';

import '../../../core/builder/code_builder_factory.dart';
import '../../../core/generation/generation_context.dart';
import '../../../core/plugin_system/capability.dart';
import '../../../core/plugin_system/plugin_interface.dart';
import '../../../core/transaction/file_operation.dart';

/// Emits a composite surface composing [children] contract nodes.
class CompositeScaffolder extends ZuraffaCodegenPlugin {
  /// Creates a scaffolder for a surface named [name] over [children].
  CompositeScaffolder({required String name, required this.children})
    : _surfaceName = name;

  /// The surface class name, e.g. `'LoginSurface'`.
  final String _surfaceName;

  /// The child contract ids composed into the surface.
  final List<String> children;

  @override
  String get id => 'skin.composite';

  @override
  String get name => 'Composite scaffolder ($_surfaceName surface)';

  @override
  Set<Capability> get provides => const {Capability.ui};

  @override
  Set<Capability> get dependsOn => const {};

  /// The `const childContracts` list the surface composes.
  Method childContractsMethod() => Method(
    (m) => m
      ..name = 'childContracts'
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'List'
          ..types.add(refer('String')),
      )
      ..body = literalList(children.map(literalString).toList()).code,
  );

  /// The composite surface class.
  Class surfaceClass() => Class(
    (b) => b
      ..name = _surfaceName
      ..modifier = ClassModifier.final$
      ..methods.add(childContractsMethod()),
  );

  /// Emits the composite surface as a standalone compilation unit.
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(surfaceClass())));

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final path = 'lib/src/skin/${_snake(_surfaceName)}.dart';
    final content = emit();
    return GenerationPlan(
      operations: [FileOperation.create(path: path, content: content)],
    );
  }

  static String _snake(String pascal) {
    final chars = <String>[];
    for (var i = 0; i < pascal.length; i++) {
      final char = pascal[i];
      final code = char.codeUnitAt(0);
      final isUpper = code >= 0x41 && code <= 0x5A;
      if (i > 0 && isUpper) chars.add('_');
      chars.add(char.toLowerCase());
    }
    return chars.join();
  }
}
