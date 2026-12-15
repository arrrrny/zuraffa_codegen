import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

import 'zuraffa_core_gate.dart';

/// The facade this generator emits, materialized on disk for a compiles-clean
/// gate, plus the kernel version it was read from.
typedef EmittedFacade = ({Directory facade, String coreVersion});

/// Emits the `zuraffa` facade [ZuraffaPackageEmitter] produces from [coreRoot]
/// under [workspace], with `zuraffa_core` pinned to [coreRoot].
///
/// A compiles-clean gate must analyze the code the generator emits against the
/// facade the generator emits (issue #272, the shape arrrrny/zuraffa_codegen#239
/// established for the route gate). Analyzing a *published* `zuraffa` instead
/// measures whatever the last release happened to carry — and `8.0.0-dev.13+`
/// is a generated facade whose public surface is exactly this emission's
/// allowlist, so a symbol the allowlist omits would read as an emitter bug
/// forever.
EmittedFacade emitFacade({
  required Directory workspace,
  required Directory coreRoot,
}) {
  final manifest = ManifestReader(
    coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
  ).read();

  final facade = Directory('${workspace.path}/zuraffa')..createSync();
  for (final operation in ZuraffaPackageEmitter().emit(manifest)) {
    final file = File('${facade.path}/${operation.path}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(operation.content!);
  }
  overrideCore(facade, coreRoot);
  return (facade: facade, coreVersion: manifest.coreVersion);
}

/// The manifest of a consumer package that resolves `package:zuraffa` from
/// [emitted]'s facade and `package:zuraffa_core` from [coreRoot].
///
/// [extraDependencies] are declared directly under `dependencies:`: emitted
/// code that imports a package beyond the two layer barrels (e.g.
/// `zorphy_annotation` for `@ZorphyState` / `ZorphyIntentBase`) makes it a
/// direct dependency of the consumer, and `depend_on_referenced_packages`
/// fails the analyze gate otherwise (zuraffa_codegen#775).
String facadeConsumerPubspec({
  required String name,
  required EmittedFacade emitted,
  required Directory coreRoot,
  Map<String, String> extraDependencies = const {},
}) =>
    'name: $name\n'
    'publish_to: none\n'
    'environment:\n'
    '  sdk: $emittedSdkConstraint\n'
    'dependencies:\n'
    '  zuraffa:\n'
    '    path: ${emitted.facade.path}\n'
    // Named directly by the kernel probes / emitted units, so it is a real
    // dependency; the override pins it to the checkout the facade was read
    // from.
    '  zuraffa_core: ^${emitted.coreVersion}\n'
    '${extraDependencies.entries.map((entry) => '  ${entry.key}: ${entry.value}\n').join()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n';
