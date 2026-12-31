/// The skeleton plugin (ZCG-010 / issue #44) — `tar.gz` bone export.
///
/// Emits a skeleton manifest: the ordered list of bone entries a feature
/// skeleton carries (`lib`, `test`, `pubspec.yaml`, …). The manifest is the
/// generator-facing description a `tar.gz` packager reads; emission is 100%
/// `package:code_builder`, deterministic, and free of any Flutter / `nocterm`
/// import (AGENTS.md 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One feature skeleton the plugin describes.
class SkeletonSpec {
  /// Creates a skeleton named [name] over [bones] entries.
  const SkeletonSpec({required this.name, this.bones = const []});

  /// The skeleton name, e.g. `'feature'`; the class is `<Name>Skeleton`.
  final String name;

  /// The bone entry paths the skeleton carries, e.g. `'lib'`.
  final List<String> bones;
}

/// Emits a skeleton manifest for one [SkeletonSpec].
class SkeletonPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [skeleton].
  SkeletonPlugin({required this.skeleton});

  /// The skeleton to describe.
  final SkeletonSpec skeleton;

  @override
  String get id => 'skeleton';

  @override
  String get name => 'Skeleton plugin (tar.gz bone manifest)';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {};

  /// The `const bones` list the skeleton carries.
  Method bonesMethod() => Method(
    (m) => m
      ..name = 'bones'
      ..returns = TypeReference(
        (t) => t
          ..symbol = 'List'
          ..types.add(refer('String')),
      )
      ..body = literalList(
        skeleton.bones.map(SpecLibrary.dartStringLiteral).toList(),
      ).code,
  );

  /// The `<Name>Skeleton` class.
  Class skeletonClass() => Class(
    (b) => b
      ..name = '${_pascal(skeleton.name)}Skeleton'
      ..modifier = ClassModifier.final$
      ..methods.add(bonesMethod()),
  );

  /// Emits the skeleton manifest as a standalone compilation unit.
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(skeletonClass())));

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final path = 'lib/src/skeleton/${_snake(skeleton.name)}_skeleton.dart';
    final content = emit();
    return GenerationPlan(
      operations: [FileOperation.create(path: path, content: content)],
    );
  }

  static String _pascal(String snake) {
    final parts = snake.split(RegExp(r'[_\-]+'));
    final buffer = <String>[];
    for (final part in parts) {
      if (part.isEmpty) continue;
      buffer.add(part[0].toUpperCase() + part.substring(1));
    }
    return buffer.join();
  }

  static String _snake(String input) {
    final chars = <String>[];
    for (var i = 0; i < input.length; i++) {
      final char = input[i];
      final code = char.codeUnitAt(0);
      final isUpper = code >= 0x41 && code <= 0x5A;
      if (i > 0 && isUpper) chars.add('_');
      chars.add(char.toLowerCase());
    }
    return chars.join();
  }
}
