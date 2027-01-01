// zci-manifest-check: ignore-file — emitter template — carries the proof.v2 header template it emits
/// The deterministic `package:zuraffa_flutter` Layer 3 emitter (ZCG-011 /
/// issue #45).
///
/// [ZuraffaFlutterPackageEmitter] is a pure function of a [Manifest] to
/// the file set of the `zuraffa_flutter` package: a pubspec that depends on
/// Flutter and `zuraffa_core` (never the umbrella `zuraffa`, never a
/// tool-time package), a barrel that re-exports `zuraffa_core` plus each
/// bridge widget, and one Flutter widget per bridge. The bridge symbols are
/// disjoint from the core surface and the capability adapters (the
/// zero-symbol-collision invariant, BUG-1173 / spec 014). Emission is 100%
/// `package:code_builder` for Dart (zero `StringBuffer`) and
/// byte-deterministic.
library;

import 'package:code_builder/code_builder.dart';
import 'package:pub_semver/pub_semver.dart';

import 'package:zuraffa_codegen/src/version.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart';

/// Emits the `zuraffa_flutter` Layer 3 package from a [Manifest].
final class ZuraffaFlutterPackageEmitter {
  /// Creates an emitter.
  const ZuraffaFlutterPackageEmitter();

  /// The canonical `zuraffa_flutter` repository URL the emitted pubspec
  /// declares.
  ///
  /// `dart pub publish --dry-run` exits 65 when neither `homepage` nor
  /// `repository` is present, and the emitted pubspec is emitter-owned: a
  /// hand-added field is reverted by the next emit (issue #267 /
  /// `arrrrny/zuraffa#2332`).
  static const String _repositoryUrl =
      'https://github.com/arrrrny/zuraffa_flutter';

  /// Plans every file of the `zuraffa_flutter` package, in sorted path order.
  List<FileOperation> emit(Manifest manifest) {
    final files = <String, String>{
      'pubspec.yaml': _pubspec(manifest),
      'lib/zuraffa_flutter.dart': _barrel(manifest),
      // Issue 2530: the deprecation barrel — the OLD public path
      // `package:zuraffa_flutter/zuraffa_flutter_testing.dart` now re-exports
      // the dev-only companion package (the in-facade `lib/src/testing/`
      // surface stayed behind in the companion, #2079/#2521).
      'lib/zuraffa_flutter_testing.dart': _companionBarrel(manifest),
      // Issue 2530: the migration note for the deprecation window.
      'CHANGELOG.md': _changelog(),
    };
    for (final bridge in manifest.bridges) {
      final path = 'lib/src/bridges/${bridge.moduleStem}.dart';
      files[path] = _bridge(manifest, bridge);
      // The root widget suite covering the bridge (issue #740): a Layer 3
      // package that emits its runtime must emit its tests too, or every
      // consumer inherits an untested bridge.
      files['test/bridges/${bridge.moduleStem}_test.dart'] = _bridgeTest(
        manifest,
        bridge,
      );
    }
    // Issue 2079: the testing entrypoint (the E2E drivers and their suites)
    // moved to the dev-only zuraffa_flutter_testing companion package — it is
    // not part of the facade's emission.
    // The zero-`go_router` Navigator 2.0 engine (issue #769): the runtime and
    // its root suite, emitted beside the bridge widgets. Issue #1865 splits the
    // facade into a parent plus part siblings, each <=600 LOC; the parent carries
    // the proof.v2 header and the parts the `part of` edge to it.
    for (final navigation in flutterNavigationFiles()) {
      final split = navigation.split;
      files[navigation.path] = _withHeader(
        manifest,
        CodeBuilderFactory.emit(split.parent),
      );
      for (final part in split.parts) {
        files[part.path] = _partOf(
          navigation.path,
          CodeBuilderFactory.emit(split.partLibrary(part)),
        );
      }
      files[navigation.testPath] = _withHeader(
        manifest,
        CodeBuilderFactory.emit(navigation.test),
      );
    }
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The `zuraffa_flutter` pubspec: Flutter + `zuraffa_core` (issue #1959)
  /// + `zorphy_annotation` (the facade parent imports it directly for the
  /// archetype annotation, issue #1998) — strictly those three runtime
  /// dependencies (issue 2079: the E2E drivers live in the dev-only
  /// companion package) — plus the zorphy build toolchain in dev_dependencies
  /// that generates the `*.zorphy.dart` parts (issue #1998).
  ///
  /// The archetype specs are emitted in the facade parent with a
  /// `part '...zorphy.dart'` directive; the part itself is a ZORPHY build
  /// output — never emitter-emitted, never hand-written (repo rules 7/12) —
  /// and `zfa self-host emit` runs the build in the target so the generated
  /// parts are present and the package compiles.
  String _pubspec(Manifest manifest) {
    final coreVersion = manifest.coreVersion;
    final lines = <String>[
      'name: zuraffa_flutter',
      'description: Layer 3 Flutter facade generated from zuraffa_core by '
          'zuraffa_codegen.',
      'version: $coreVersion',
      'repository: $_repositoryUrl',
      'environment:',
      '  sdk: $emittedSdkConstraint',
      '  flutter: \'$emittedFlutterConstraint\'',
      'dependencies:',
      '  flutter:',
      '    sdk: flutter',
    ];
    // A compatible range, never a bare exact pin (#553): the facade is
    // EMITTED from one core version, but ecosystem Flutter packages depend on
    // `zuraffa_core: ^8.0.0-dev.N`, and an exact `8.0.0-dev.N` pin makes
    // those two constraints unsatisfiable in one solve. The lower bound is
    // the version the facade was emitted from (templated from the manifest,
    // never a literal) and the upper bound is the next major. The facade
    // depends on `zuraffa_core`, not the umbrella `zuraffa`: the layer-2 DI
    // (`ZuraffaBootstrap`, `ZfaContainer`) and the zorphy re-export live in
    // zuraffa_core's barrel (zuraffa_core#562/#564), so the umbrella is not a
    // runtime dependency (issue #1959).
    //
    // No runtime-only adapter is declared: `go_router` is a Flutter-consumer
    // concern, deliberately absent from the Layer 3 boundary (#99), and a
    // declared-but-unimported dependency is exactly the bug this emitter
    // shipped once (issue #417).
    lines.add(
      '  zuraffa_core: \'>=$coreVersion '
      '<${Version.parse(coreVersion).major + 1}.0.0\'',
    );
    // The facade parent imports `package:zorphy_annotation` directly for the
    // `@ZorphyValue()` archetype annotation (issue #1998), so it is a runtime
    // dependency the emitted `lib/` compiles against. The constraint uses the
    // same intersection policy as the `zuraffa` pubspec (never below the
    // kernel's pin nor the generator's floor).
    lines.add('  zorphy_annotation: ${_zorphyAnnotationConstraint(manifest)}');
    // Issue 2079: the E2E drivers — the in-process flutter_test backend and
    // the live vm_service backend — moved to the dev-only
    // `zuraffa_flutter_testing` companion package, so the facade runtime
    // dependencies stop at flutter / zuraffa_core / zorphy_annotation.
    // flutter_test stays in dev_dependencies for the facade's own bridge
    // suites; the companion carries flutter_test + vm_service for the drivers
    // it ships.
    lines.addAll([
      'dev_dependencies:',
      // The facade's own bridge suites (issue #740) are widget tests.
      '  flutter_test:',
      '    sdk: flutter',
      // Flutter 3.50 deprecates `package:flutter/material.dart` in favor of
      // `package:material_ui/material_ui.dart`; the emitted bridge suites
      // import the current Material API (issue #1940).
      '  material_ui: ^1.14.0',
      // Issue 1998: the facade emits Zorphy archetypes, so the generated
      // `*.zorphy.dart` parts come from a ZORPHY build (build_runner + zorphy);
      // `zfa self-host emit` runs that build in the target. The parts are build
      // output — never emitter-emitted, never hand-written.
      '  build_runner: ^2.16.1',
      '  zorphy: $packageZorphyConstraint',
      // The facade's lint rule set is package:flutter_lints: declaring it here
      // is what lets the root `analysis_options.yaml` include it instead of
      // hand-maintaining a copy of its rules (issue #773).
      '  flutter_lints: ^6.0.0',
      // The mutation gate's toolchain. `.github/workflows/mutation.yml` calls the
      // fleet's reusable workflow, whose steps run both from THIS package's own
      // resolution, so they must be declared here. They are dev-only and stripped
      // from the publish set.
      '  zuraffa_mutation_gate: ^0.20.1',
      '  zuraffa_mutation_test: ^2.0.9',
      // The federated-plugin reusable workflow (`ci.yml` federated-gate) runs
      // `dart run zuraffa_ci:zci manifest-check` / `workspace all` from this
      // package's own resolution, so the engine must be declared here.
      '  zuraffa_ci: ^1.5.12',
      // Issue 2530: the deprecation barrel re-exports the dev-only
      // zuraffa_flutter_testing companion, so the facade dev-depends on it by
      // path (the facade dev path). It stays out of `dependencies:` — the
      // companion adds no production dependency (issue #2079).
      // Issue 2653: the companion is emitted INSIDE the facade dir
      // (<flutterDir>/zuraffa_flutter_testing, see self_host_command.dart),
      // so the facade dev path is same-level. A `../` path escapes the facade
      // and does not resolve when the facade is at the repo root (the
      // arrrrny/zuraffa_flutter layout).
      '  zuraffa_flutter_testing:',
      '    path: ./zuraffa_flutter_testing',
      '',
      // Workspace: the zuraffa_background* federated-plugin family and the
      // verification harness resolve as workspace members so the root `dart pub get`
      // (and the analyze that descends into them) resolves every package in one
      // pass — issue #130, and #141: the harness takes zuraffa_flutter by path while
      // its zuraffa_ui dev-dependency is hosted, and a workspace lets the hosted
      // constraint read the local facade version instead of mixing path-vs-hosted.
      'workspace:',
      '  - zuraffa_background',
      '  - zuraffa_background_platform_interface',
      '  - zuraffa_background_android',
      '  - zuraffa_background_darwin',
      '  - verification',
    ]);
    return '${lines.join('\n')}\n';
  }

  /// The `zorphy_annotation` constraint the emitted facade pubspec pins —
  /// the same intersection policy as the `zuraffa` pubspec
  /// (`_zorphyAnnotationConstraint`): never below the kernel's pin nor the
  /// generator's floor, so the facade re-exporting the emitted archetype
  /// annotations cannot resolve one below the emitter's.
  String _zorphyAnnotationConstraint(Manifest manifest) {
    final declared = VersionConstraint.parse(
      manifest.zorphyAnnotationConstraint,
    );
    final floorConstraint = VersionConstraint.parse(
      packageZorphyAnnotationConstraint,
    );
    final intersection = declared.intersect(floorConstraint);
    if (intersection == floorConstraint) {
      return packageZorphyAnnotationConstraint;
    }
    final selected = intersection == declared || intersection.isEmpty
        ? manifest.zorphyAnnotationConstraint
        : intersection.toString();
    return selected.startsWith('^') ? selected : "'$selected'";
  }

  /// The compiler-only `Zfa*Descriptor` symbols hidden from the
  /// `zuraffa_core` umbrella export of the `lib/zuraffa_flutter.dart` barrel.
  ///
  /// Derived from `ZfaLayerSpec.hiddenExports` — the single owner of the
  /// facade's public surface — so the flutter barrel cannot drift from the
  /// core facade's hide list. The umbrella re-exports exactly `runtime.dart`
  /// and `durable.dart` (ZFC-024) and every hidden name lives in one of them,
  /// so hiding the spec's hidden names from the umbrella is equivalent to the
  /// core facade's curated hide (issue #2189).
  static List<String> _coreHiddenSymbols() {
    final names = <String>{
      for (final hidden in ZfaLayerSpec.fromTrusted().hiddenExports.values)
        ...hidden,
    };
    return names.toList()..sort();
  }

  /// The `zuraffa_flutter` barrel: the `zuraffa_core` surface plus each
  /// bridge.
  String _barrel(Manifest manifest) {
    final library = CodeBuilderFactory.buildLibrary(
      directives: [
        // The core surface is exported with the compiler-only
        // `Zfa*Descriptor` specs hidden, via `ZfaLayerSpec` — the bare
        // umbrella export leaked them (issue #2189).
        Directive.export(SpecUrls.zuraffaCore, hide: _coreHiddenSymbols()),
        for (final bridge in manifest.bridges)
          Directive.export('src/bridges/${bridge.moduleStem}.dart'),
        for (final navigation in flutterNavigationFiles())
          Directive.export(navigation.path.replaceFirst('lib/', '')),
      ],
    );
    return _withHeader(manifest, CodeBuilderFactory.emit(library));
  }

  /// Issue 2530: the deprecation barrel — a thin re-export of the dev-only
  /// `zuraffa_flutter_testing` companion at the OLD public path, so #2001
  /// consumers keep compiling during the migration window. It re-exports the
  /// companion package (not the in-facade `lib/src/testing/` surface, which
  /// stayed behind in the companion, #2079/#2521) and adds no production
  /// dependency: the facade dev-depends on the companion by path (see
  /// `_pubspec`) and consumers add it to their own `dev_dependencies`.
  String _companionBarrel(Manifest manifest) {
    final library = CodeBuilderFactory.buildLibrary(
      directives: [
        Directive.export(
          'package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart',
        ),
      ],
    );
    return _withHeader(
      manifest,
      '// ignore: depend_on_referenced_packages\n'
      '${CodeBuilderFactory.emit(library)}',
    );
  }

  /// Issue 2530: the facade `CHANGELOG.md` migration note — the old import
  /// path now re-exports the companion, the exact consumer `dev_dependencies:`
  /// edit, and the later-major removal policy.
  String _changelog() =>
      '\n# Changelog\n\n## Unreleased — deprecation window for the `zuraffa_flutter_testing` import path\n\nThe E2E testing drivers moved to the dev-only `zuraffa_flutter_testing`\ncompanion package (issues #2079 / #2521). During the deprecation window the\nlegacy import path keeps working:\n\n- Old path: `package:zuraffa_flutter/zuraffa_flutter_testing.dart`\n- Companion path: `package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart`\n\n`lib/zuraffa_flutter_testing.dart` is a thin re-export of the companion, so\nexisting #2001 consumers keep compiling.\n\nConsumers add the companion to their dev dependencies:\n\n```yaml\ndev_dependencies:\n  zuraffa_flutter_testing: <companion version>\n```\n\nThe legacy barrel is removed in a later major, after the window has been\nannounced and consumers have migrated (issue #2530).\n';

  /// One Flutter bridge widget, e.g. `CleanView`.
  ///
  /// The bridge's real contract lives in [flutterBridgeLibrary] (issue #489):
  /// this emitter owns the file header and the path, never the widget body.
  String _bridge(Manifest manifest, WidgetBridgeDescriptor bridge) {
    final spec = flutterBridgeLibrary(bridge);
    return _withHeader(manifest, CodeBuilderFactory.emit(spec));
  }

  /// The root widget test covering [bridge] (issue #740).
  String _bridgeTest(Manifest manifest, WidgetBridgeDescriptor bridge) {
    final spec = flutterBridgeTestLibrary(bridge);
    return _withHeader(manifest, CodeBuilderFactory.emit(spec));
  }

  /// Prepends the `proof.v2` provenance header to [source].
  String _withHeader(Manifest manifest, String source) =>
      '${_header(manifest.coreVersion)}\n\n$source';

  /// The two-line `proof.v2` provenance header.
  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa_flutter | layer:3 | '
      'source:zuraffa_core@$coreVersion';

  /// A split part's content: the `part of` edge to the parent, then the bare
  /// part body. Parts carry no proof.v2 header of their own — the parent does.
  String _partOf(String parentPath, String body) =>
      "part of '${parentPath.split('/').last}';\n\n$body";
}
