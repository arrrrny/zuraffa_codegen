/// The package SDK plugin (ZCG-010 / issue #44) — `zfa package create`.
///
/// Scaffolds a reusable Zuraffa v8 package: a `<Name>Package` class carrying
/// its `zfa.package_mode`, a `PackageCompatibility` declaration and the
/// `PackageAgentTools` bridge (both from `package:zuraffa/zuraffa.dart`).
/// Emission is 100% `package:code_builder`, deterministic, and free of any
/// Flutter / `nocterm` import (AGENTS.md 2, 6).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';

/// One reusable package the plugin scaffolds.
class PackageSpec {
  /// Creates a package named [name] running in [mode].
  const PackageSpec({required this.name, required this.mode});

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
  String get name => 'Package plugin (zfa package create SDK scaffold)';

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
      ..body = literalString(package.mode).code,
  );

  /// The `<Name>Package` class implementing compatibility + usecase tooling.
  Class packageClass() => Class(
    (b) => b
      ..name = '${_pascal(package.name)}Package'
      ..modifier = ClassModifier.final$
      ..implements.addAll([
        SpecLibrary.zuraffa('PackageCompatibility'),
        SpecLibrary.zuraffa('PackageAgentTools'),
      ])
      ..methods.add(modeGetter()),
  );

  /// Emits the package scaffold as a standalone compilation unit.
  String emit() => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffa))
        ..body.add(packageClass()),
    ),
  );

  static String _pascal(String snake) {
    final parts = snake.split(RegExp(r'[_\-]+'));
    final buffer = <String>[];
    for (final part in parts) {
      if (part.isEmpty) continue;
      buffer.add(part[0].toUpperCase() + part.substring(1));
    }
    return buffer.join();
  }
}
