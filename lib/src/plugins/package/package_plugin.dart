/// The package SDK plugin (ZCG-010 / issue #44) — `zfa make package`.
///
/// Scaffolds a reusable Zuraffa v8 package: a `<Name>Package` class carrying
/// its `zfa.package_mode`.
///
/// The pre-v8 scaffold also emitted `implements PackageCompatibility,
/// PackageAgentTools` — two hand-written v7 Layer 3 marker interfaces the v8
/// facade does not carry (issue #272). They are retired rather than re-homed:
/// nothing in the v8 kernel reads them, so the emitted class declares only the
/// mode contract it actually owns. Emission is 100% `package:code_builder`,
/// deterministic, and free of any Flutter / `nocterm` import (AGENTS.md 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// One reusable package the plugin scaffolds.
class PackageSpec {
  /// Creates a package named [name] running in [mode].
  const PackageSpec({required this.name, required this.mode});

  /// The mode every package runs in unless a step overrides it.
  static const String defaultMode = 'zfa.package_mode';

  /// The package name, e.g. `'ledger'`; the class is `<Name>Package`.
  final String name;

  /// The package mode contract id, e.g. `'zfa.package_mode'`.
  final String mode;
}

/// Emits a v8 package scaffold for one [PackageSpec].
class PackagePlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [package].
  PackagePlugin({required this.package});

  /// The package to scaffold.
  final PackageSpec package;

  @override
  String get id => 'package';

  @override
  String get name => 'Package plugin (zfa make package SDK scaffold)';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {};

  /// The `mode` getter returning the package mode contract id.
  Method modeGetter() => Method(
    (m) => m
      ..name = 'mode'
      ..type = MethodType.getter
      ..returns = refer('String')
      ..body = SpecLibrary.dartStringLiteral(package.mode).code,
  );

  /// The `<Name>Package` class carrying the package mode contract.
  Class packageClass() => Class(
    (b) => b
      ..name = '${_pascal(package.name)}Package'
      ..modifier = ClassModifier.final$
      ..methods.add(modeGetter()),
  );

  /// Emits the package scaffold as a standalone compilation unit.
  String emit() =>
      CodeBuilderFactory.emit(Library((b) => b..body.add(packageClass())));

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final stem = snakeCase(_normalized(package.name));
    final path = 'lib/src/package/${stem}_package.dart';
    return GenerationPlan(
      operations: [FileOperation.create(path: path, content: emit())],
    );
  }

  /// [name] with every word separator the class name splits on normalized to
  /// `_`, so `_pascal` and the file stem agree on a hyphenated name
  /// (`ledger-book` → `LedgerBookPackage` in `ledger_book_package.dart`).
  static String _normalized(String name) => name.replaceAll('-', '_');

  static String _pascal(String snake) {
    final parts = _normalized(snake).split('_');
    final buffer = <String>[];
    for (final part in parts) {
      if (part.isEmpty) continue;
      buffer.add(part[0].toUpperCase() + part.substring(1));
    }
    return buffer.join();
  }
}
