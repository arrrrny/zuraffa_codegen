// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// The `package:zuraffa_flutter` Layer 3 emitter (ZCG-011 / issue #45).
///
/// The emitter is a pure function of a [Manifest] to the file set of the
/// `zuraffa_flutter` package: a pubspec that depends on Flutter and
/// `zuraffa_core` (never the umbrella `zuraffa`, and ZERO tool-time packages),
/// a barrel that re-exports `zuraffa_core` plus each bridge widget, and one
/// Flutter widget per bridge. The bridge symbols are disjoint from the core
/// surface and the capability adapters (the zero-symbol-collision invariant,
/// BUG-1173 / spec 014), and the whole emission is byte-deterministic.
/// The symbols hidden by the barrel's `zuraffa_core` export, or empty when
/// the export is bare. Whitespace-tolerant: `code_builder` emits the hide
/// clause multi-line (one indented name per line).
Set<String> _hiddenCoreSymbols(String barrel) {
  final match = RegExp(
    r"export 'package:zuraffa_core/zuraffa_core\.dart'\s+hide\s+([^;]+);",
  ).firstMatch(barrel);
  if (match == null) return <String>{};
  return match
      .group(1)!
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet();
}

void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.1',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [CapabilityDescriptor(name: 'session')],
    bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
  );

  Map<String, String> emitMap(Manifest m) => {
    for (final op in ZuraffaFlutterPackageEmitter().emit(m))
      op.path: op.content!,
  };

  group('ZuraffaFlutterPackageEmitter', () {
    test('emits a sorted file set: pubspec, barrel and one bridge', () {
      final paths = ZuraffaFlutterPackageEmitter()
          .emit(manifest)
          .map((o) => o.path)
          .toList();

      expect(
        paths,
        orderedEquals(List<String>.from(paths)..sort()),
        reason: 'file operations must be emitted in sorted path order',
      );
      expect(paths, contains('pubspec.yaml'));
      expect(paths, contains('lib/zuraffa_flutter.dart'));
      expect(paths, contains('lib/src/bridges/clean_view.dart'));
      expect(
        paths,
        contains('test/bridges/clean_view_test.dart'),
        reason: 'the bridge test ships beside the bridge, under test/bridges/',
      );
    });

    test('the pubspec depends on flutter + zuraffa_core, never the umbrella, no tool-time package', () {
      final files = emitMap(manifest);
      final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;

      expect(deps.keys, contains('flutter'));
      // Issue #1959: the facade depends on zuraffa_core — which carries the
      // layer-2 DI and the zorphy re-export (zuraffa_core#562/#564) — never
      // on the umbrella `zuraffa`.
      expect(deps.keys, contains('zuraffa_core'));
      expect(
        deps['zuraffa_core'],
        '>=8.0.0-dev.1 <9.0.0',
        reason: 'a compatible range (#553), never a bare exact pin',
      );
      expect(
        deps.keys,
        isNot(contains('zuraffa')),
        reason:
            'the umbrella zuraffa is not a flutter facade dependency '
            '(issue #1959)',
      );

      const toolTime = ['analyzer', 'code_builder', 'dart_style', 'args'];
      for (final pkg in toolTime) {
        expect(
          deps.keys,
          isNot(contains(pkg)),
          reason: 'Layer 3 must not depend on tool-time package $pkg',
        );
      }
      expect(
        deps.keys,
        isNot(contains('vm_service')),
        reason:
            'issue 2079: the vm_service backend moved to the dev-only '
            'zuraffa_flutter_testing companion package, so the facade runtime '
            'no longer declares it',
      );
      expect(
        deps.keys.toSet(),
        equals({'flutter', 'zuraffa_core', 'zorphy_annotation'}),
        reason:
            'issue 2079: zuraffa_flutter runtime dependencies are strictly '
            'flutter, zuraffa_core and zorphy_annotation',
      );
      final devDependencies = doc['dev_dependencies'] as YamlMap;
      expect(
        devDependencies.keys,
        contains('flutter_test'),
        reason:
            'issue 2079: the facade keeps flutter_test as a dev dependency for '
            'its own bridge suites (it is not a runtime dependency)',
      );
    });

    test('no emitted facade file calls the removed ZfaE2eTreeDiff.between factory (#1998)', () {
      final files = emitMap(manifest);
      for (final entry in files.entries) {
        expect(
          entry.value,
          isNot(contains('ZfaE2eTreeDiff.between(')),
          reason:
              '${entry.key} still calls the removed '
              'ZfaE2eTreeDiff.between factory; use '
              'ZfaE2eWireCodec.treeDiffBetween (issue #1998)',
        );
        expect(
          entry.value,
          isNot(contains('ZfaE2eWireCodec.treeDiffBetween')),
          reason:
              'the #1998 codec usage lives in the dev-only companion package, '
              'not the facade (issue 2079)',
        );
      }
    });

    test('every pubspec dependency is imported by an emitted Dart file', () {
      // The full catalog: the minimal fixture emits no archetype, so it would
      // not exercise the zorphy_annotation runtime dependency (issue #2079
      // keeps it in the facade runtime set).
      final full = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result', 'ZfaContext'],
        capabilities: ManifestReader.kCapabilities
            .map((n) => CapabilityDescriptor(name: n))
            .toList(),
        bridges: ManifestReader.kBridges
            .map((n) => WidgetBridgeDescriptor(widgetClass: n))
            .toList(),
      );
      final files = emitMap(full);
      final pubspec = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final deps = (pubspec['dependencies'] as YamlMap).keys.cast<String>();
      final dartSources = files.entries
          .where((e) => e.key.endsWith('.dart'))
          .map((e) => e.value)
          .join('\n');

      for (final dep in deps) {
        if (dep == 'zorphy_annotation') {
          // Issue 2079 keeps zorphy_annotation in the facade runtime set — the
          // facade parent's archetype annotation (#1998), pinned by the strict
          // runtime-set assertion above. The simplified test manifests do not
          // emit the archetype spec that imports it, so the #417 used-dependency
          // check is deliberately applied to the rest.
          continue;
        }
        expect(
          dartSources.contains('package:$dep/'),
          isTrue,
          reason:
              'dependency "$dep" is declared in pubspec.yaml but no emitted '
              'file imports package:$dep/ (issue #417)',
        );
      }
    });

    test('the pubspec declares the canonical repository url', () {
      final doc = loadYaml(emitMap(manifest)['pubspec.yaml']!) as YamlMap;

      // `dart pub publish --dry-run` exits 65 when neither `homepage` nor
      // `repository` is declared, so the emitter owns this line
      // (issue #267 / zuraffa#2332).
      expect(doc['repository'], 'https://github.com/arrrrny/zuraffa_flutter');
    });

    group('pubspec floors and root test dev dependencies (issue #773)', () {
      YamlMap pubspec() =>
          loadYaml(emitMap(manifest)['pubspec.yaml']!) as YamlMap;

      /// The Flutter releases that moved the bundled Dart line, oldest first.
      ///
      /// Flutter ships a bundled Dart SDK, so a Flutter floor is only
      /// meaningful next to the Dart SDK it brings: `3.47.0` ships Dart
      /// `3.13.0` and `3.50.0` ships Dart `3.14.0`. Add a row when a new
      /// Flutter line moves the bundled Dart.
      const bundledDart = {'3.47.0': '3.13.0', '3.50.0': '3.14.0'};

      test('the Flutter floor never admits a Flutter below the sdk floor', () {
        final environment = pubspec()['environment'] as YamlMap;
        final sdk = VersionConstraint.parse(environment['sdk'] as String);
        final flutter = VersionConstraint.parse(
          environment['flutter'] as String,
        );

        expect(environment['flutter'], emittedFlutterConstraint);

        // The floor is the lowest Flutter this constraint admits.
        final floor = Version.parse(
          (environment['flutter'] as String).replaceFirst('>=', ''),
        );
        final dart = bundledDart['$floor'];
        expect(
          dart,
          isNotNull,
          reason:
              'Flutter $floor is not in the bundled-Dart table: record the '
              'Dart SDK it ships before declaring it as a floor',
        );
        expect(
          sdk.allows(Version.parse(dart!)),
          isTrue,
          reason:
              'the emitted pubspec declares `sdk: $sdk` but `flutter: '
              '$flutter`, and Flutter $floor ships Dart $dart: the Flutter '
              'floor admits a Flutter that cannot satisfy the sdk floor',
        );
      });

      test('the Flutter floor is at or above the consumer harness floor', () {
        final environment = pubspec()['environment'] as YamlMap;
        final flutter = VersionConstraint.parse(
          environment['flutter'] as String,
        );

        // `zuraffa_flutter`'s `verification/pubspec.yaml` and
        // `tools/flutter_smoke_gate.sh` declare `flutter: '>=3.47.0'`; the
        // emitted facade must never undercut the harness that proves it.
        expect(
          VersionConstraint.parse('>=3.47.0').allowsAll(flutter),
          isTrue,
          reason:
              '`flutter: $flutter` admits Flutter versions below the 3.47.0 '
              'floor the consumer verification harness and smoke gate declare',
        );
      });

      test('the root test tree declares every package it imports', () {
        final doc = pubspec();
        final dependencies = doc['dependencies'] as YamlMap;
        final devDependencies = doc['dev_dependencies'] as YamlMap;

        expect(
          dependencies.containsKey('flutter_test'),
          isFalse,
          reason:
              'issue 2079: flutter_test is not a facade runtime dependency; '
              'it moved to the dev-only companion package and to the facade\'s '
              'own dev_dependencies for its bridge suites',
        );
        expect(
          devDependencies.containsKey('flutter_test'),
          isTrue,
          reason:
              'issue 2079: the facade keeps flutter_test as a dev dependency '
              'for its own bridge suites',
        );
        expect(
          devDependencies.keys,
          contains('flutter_lints'),
          reason:
              'the facade is analyzed against package:flutter_lints, so the '
              'emitter owns declaring it',
        );
        expect(
          devDependencies.keys,
          contains('material_ui'),
          reason:
              'issue #1940: only the emitted test/ suites import material_ui, '
              'so it is a dev dependency',
        );
        expect(
          dependencies.containsKey('material_ui'),
          isFalse,
          reason:
              'material_ui is test-only: declaring it as a runtime dependency '
              'pulls cupertino_ui, intl and flutter_localizations into every '
              'consumer',
        );

        final files = emitMap(manifest);
        final declared = <String>{
          ...dependencies.keys.cast<String>(),
          ...devDependencies.keys.cast<String>(),
          doc['name'] as String,
        };
        files.forEach((path, content) {
          if (!path.startsWith('test/') || !path.endsWith('.dart')) return;
          for (final match in RegExp(
            r'package:([a-z0-9_]+)/',
          ).allMatches(content)) {
            expect(
              declared,
              contains(match.group(1)),
              reason:
                  '$path imports package:${match.group(1)}/ but the emitted '
                  'pubspec declares neither a dependency nor a dev dependency '
                  'for it',
            );
          }
        });
      });

      test('issue 2530: the facade re-adds the barrel re-exporting the '
          'companion, while the drivers stay in the companion', () {
        final files = emitMap(manifest);
        // The deprecation barrel returns at the OLD public path
        // (package:zuraffa_flutter/zuraffa_flutter_testing.dart) but points at
        // the dev-only companion package — the in-facade `lib/src/testing/`
        // surface stayed behind in the companion (#2079/#2521).
        final barrel = files['lib/zuraffa_flutter_testing.dart'];
        expect(
          barrel,
          isNotNull,
          reason:
              'issue 2530: the facade re-adds the deprecation barrel '
              'lib/zuraffa_flutter_testing.dart during the window',
        );
        expect(
          barrel,
          contains(
            "export 'package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart';",
          ),
          reason:
              'issue 2530: the barrel re-exports the companion package, '
              'not the in-facade testing surface',
        );
        expect(
          barrel,
          isNot(contains('src/testing/')),
          reason:
              'issue 2530: the barrel does not re-export the in-facade '
              'lib/src/testing/ surface (that stayed in the companion)',
        );
        // The drivers themselves remain in the companion, not the facade.
        expect(
          files.keys,
          isNot(contains('lib/src/testing/zfa_widget_e2e_driver.dart')),
          reason:
              'issue 2079/2530: the flutter_test backend stays in the '
              'companion, not the facade lib/',
        );
        expect(
          files.keys,
          isNot(contains('lib/src/testing/zfa_vm_service_e2e_driver.dart')),
          reason:
              'issue 2079/2530: the vm_service backend stays in the '
              'companion, not the facade lib/',
        );
        expect(
          files.keys,
          isNot(contains('test/testing/zfa_e2e_driver_test.dart')),
          reason:
              'issue 2079/2530: the generated suites stay with the '
              'drivers in the companion',
        );
      });

      test('issue 2530: the companion is a facade DEV dependency, never '
          'runtime', () {
        final files = emitMap(manifest);
        final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
        final deps = doc['dependencies'] as YamlMap;
        final dev = doc['dev_dependencies'] as YamlMap;

        expect(
          deps.keys,
          isNot(contains('zuraffa_flutter_testing')),
          reason:
              'issue 2530: the barrel must stay out of the facade runtime '
              'dependencies (the companion is dev-only, per #2079)',
        );
        expect(
          dev.keys,
          contains('zuraffa_flutter_testing'),
          reason:
              'issue 2530: the facade dev-depends on the companion so the '
              'barrel resolves in the facade build (the facade dev path)',
        );
        expect(
          dev['zuraffa_flutter_testing'],
          isA<YamlMap>(),
          reason:
              'issue 2530: the companion is referenced by path (the facade '
              'dev path), not a published version',
        );
        expect(
          (dev['zuraffa_flutter_testing'] as YamlMap)['path'],
          './zuraffa_flutter_testing',
          reason:
              'issue 2653: the facade is at the repo root and the companion is '
              'emitted inside the facade dir (<flutterDir>/zuraffa_flutter_testing), '
              'so the dev path is same-level — a ../ path escapes the facade '
              'and does not resolve',
        );
      });

      test('issue 2653: the facade companion dev path is same-level and never '
          'escapes the facade directory', () {
        final files = emitMap(manifest);
        final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
        final dev = doc['dev_dependencies'] as YamlMap;
        final path =
            (dev['zuraffa_flutter_testing'] as YamlMap)['path'] as String;
        expect(
          path,
          './zuraffa_flutter_testing',
          reason: 'issue 2653: the companion sits beside the facade pubspec',
        );
        expect(
          path,
          isNot(contains('..')),
          reason:
              'issue 2653: a ../ path would point outside the facade dir and '
              'not resolve when the facade is at the repo root',
        );
      });

      test('issue 2530: the emitted CHANGELOG carries the migration note', () {
        final files = emitMap(manifest);
        final changelog = files['CHANGELOG.md'];
        expect(
          changelog,
          isNotNull,
          reason:
              'issue 2530: the facade emits a CHANGELOG with the '
              'migration note',
        );
        expect(
          changelog,
          contains('package:zuraffa_flutter/zuraffa_flutter_testing.dart'),
          reason: 'issue 2530: names the OLD import path',
        );
        expect(
          changelog,
          contains(
            'package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart',
          ),
          reason: 'issue 2530: names the companion path',
        );
        expect(
          changelog,
          contains('dev_dependencies'),
          reason: 'issue 2530: gives the exact consumer dev_dependencies edit',
        );
        expect(
          changelog,
          contains('later major'),
          reason: 'issue 2530: states removal happens in a later major',
        );
      });
    });

    test('every emitted Dart file carries the proof.v2 provenance header', () {
      emitMap(manifest).forEach((path, content) {
        if (!path.endsWith('.dart')) return;
        if (content.contains('part of ')) {
          // Part files are `part of` a facade that carries the provenance
          // header; the #1865 split keeps the header on the parent.
          expect(
            content,
            contains('part of '),
            reason: '$path is a part without a part-of directive',
          );
          return;
        }
        expect(
          content,
          startsWith('// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'),
          reason: '$path is missing the GENERATED header',
        );
        expect(
          content,
          contains(
            '// proof.v2 | package:zuraffa_flutter | layer:3 | '
            'source:zuraffa_core@8.0.0-dev.1',
          ),
          reason: '$path is missing the proof.v2 provenance line',
        );
      });
    });

    test(
      'the barrel re-exports zuraffa_core (hidden) and each bridge module',
      () {
        final barrel = emitMap(manifest)['lib/zuraffa_flutter.dart']!;
        // Negative control: the umbrella is still exported — now with the
        // compiler-only descriptors hidden — and the bridge module is still
        // re-exported (issue #2189; the bare export leaked the descriptors).
        expect(
          barrel,
          contains("export 'package:zuraffa_core/zuraffa_core.dart'"),
        );
        expect(
          _hiddenCoreSymbols(barrel),
          isNotEmpty,
          reason: 'the umbrella export must hide the compiler-only specs',
        );
        expect(barrel, contains("export 'src/bridges/clean_view.dart';"));
      },
    );

    test(
      'issue 2189: the flutter barrel hides exactly the compiler-only specs',
      () {
        final barrel = emitMap(manifest)['lib/zuraffa_flutter.dart']!;
        expect(
          _hiddenCoreSymbols(barrel),
          {
            'ZfaCapabilityDescriptor',
            'ZfaDiBootstrapDescriptor',
            'ZfaLinkDescriptor',
            'ZfaWidgetBridgeDescriptor',
          },
          reason:
              'exactly the compiler-only descriptors are hidden (no over-hide)',
        );
        // The bare (leaky) umbrella export is gone.
        expect(
          barrel,
          isNot(contains("export 'package:zuraffa_core/zuraffa_core.dart';")),
          reason: 'a bare umbrella export would leak the descriptors',
        );
      },
    );

    test('bridge symbols never collide with the core surface or adapters', () {
      // The standard catalog is collision-free across both emitted packages.
      final full = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result', 'ZfaContext'],
        capabilities: ManifestReader.kCapabilities
            .map((n) => CapabilityDescriptor(name: n))
            .toList(),
        bridges: ManifestReader.kBridges
            .map((n) => WidgetBridgeDescriptor(widgetClass: n))
            .toList(),
      );
      expect(full.collisions, isEmpty);
      final zuraffaSymbols = full.publicSurface.toSet()
        ..addAll(full.adapterSymbols);
      for (final bridge in full.bridgeSymbols) {
        expect(
          zuraffaSymbols,
          isNot(contains(bridge)),
          reason: 'bridge $bridge collides with a zuraffa symbol',
        );
      }
    });

    test('emission is byte-deterministic', () {
      expect(emitMap(manifest), emitMap(manifest));
    });

    test('golden: the CleanView bridge is pinned byte-for-byte', () {
      final bridge = emitMap(manifest)['lib/src/bridges/clean_view.dart']!;
      expect(bridge, r'''// GENERATED BY zuraffa_codegen — DO NOT EDIT
// proof.v2 | package:zuraffa_flutter | layer:3 | source:zuraffa_core@8.0.0-dev.1

import 'package:flutter/widgets.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// `CleanView` bridge widget (Layer 3).
///
/// The feature-view shell: it renders the [AsyncSlice] slot the slice
/// is in and scopes a [ZfaContext] for the subtree, so a view never
/// reaches for an ambient context of its own.
///
/// With no ancestor scope, each mounted element falls back to its own
/// root [ZfaContext] — never one shared app-wide — so fallback
/// dispatches keep distinct trace identity and cancellation.
final class CleanView<T> extends StatefulWidget {
  const CleanView({
    super.key,
    required this.slice,
    required this.ready,
    this.loading,
    this.empty,
    this.error,
    this.context,
  });

  final AsyncSlice<T> slice;

  final Widget Function(BuildContext, T) ready;

  final WidgetBuilder? loading;

  final WidgetBuilder? empty;

  final Widget Function(BuildContext, AppFailure)? error;

  final ZfaContext? context;

  /// The context scoped by the nearest [CleanView].
  static ZfaContext of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ZfaContextScope>();
    return scope?.context ?? ZfaContext.root();
  }

  @override
  State<CleanView<T>> createState() {
    return _CleanViewState<T>();
  }
}

final class _CleanViewState<T> extends State<CleanView<T>> {
  final ZfaContext _rootContext = ZfaContext.root();

  @override
  Widget build(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<_ZfaContextScope>();
    final scoped = widget.context ?? inherited?.context ?? _rootContext;
    return _ZfaContextScope(
      context: scoped,
      child: Builder(
        builder: (context) => switch (widget.slice) {
          AsyncSliceIdle<T>() =>
            widget.empty?.call(context) ?? const SizedBox.shrink(),
          AsyncSliceLoading<T>() =>
            widget.loading?.call(context) ?? const SizedBox.shrink(),
          AsyncSliceReady<T>(:final data) => widget.ready(context, data),
          AsyncSliceFailed<T>(:final failure) =>
            widget.error?.call(context, failure) ?? const SizedBox.shrink(),
        },
      ),
    );
  }
}

final class _ZfaContextScope extends InheritedWidget {
  const _ZfaContextScope({required this.context, required super.child});

  final ZfaContext context;

  @override
  bool updateShouldNotify(_ZfaContextScope oldWidget) {
    return !identical(oldWidget.context, context);
  }
}
''');
    });

    group('zorphy floors derive from lib/src/version.dart (issue #2059)', () {
      test('the emitted pubspec pins zorphy and zorphy_annotation to the '
          'version.dart constants', () {
        final doc = loadYaml(emitMap(manifest)['pubspec.yaml']!) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;
        final devDependencies = doc['dev_dependencies'] as YamlMap;

        expect(
          devDependencies['zorphy'],
          packageZorphyConstraint,
          reason:
              'the facade dev-dependency must derive from '
              'packageZorphyConstraint, never a frozen literal (issue #2059)',
        );
        expect(
          dependencies['zorphy_annotation'],
          packageZorphyAnnotationConstraint,
          reason:
              'the facade annotation constraint must derive from '
              'packageZorphyAnnotationConstraint (issue #2059)',
        );
      });

      test('a declared annotation constraint below the floor clamps to the '
          'version.dart floor (issue #2059)', () {
        const clamped = Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: ['Result'],
          capabilities: [CapabilityDescriptor(name: 'session')],
          bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
          zorphyAnnotationConstraint: '^3.0.0',
        );
        final doc = loadYaml(emitMap(clamped)['pubspec.yaml']!) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;
        final devDependencies = doc['dev_dependencies'] as YamlMap;

        expect(
          dependencies['zorphy_annotation'],
          packageZorphyAnnotationConstraint,
          reason:
              'a declared constraint below the floor must never emit '
              'below packageZorphyAnnotationConstraint (issue #2059)',
        );
        expect(
          devDependencies['zorphy'],
          packageZorphyConstraint,
          reason:
              'the dev-dependency floor tracks the same version.dart '
              'constant (issue #2059)',
        );
      });

      test('a partial overlap emits the intersection itself (issue #2383)', () {
        // The mutant builtin.op.eq_0 (issue #2383) flips `==` to `!=` in
        // ZuraffaFlutterPackageEmitter._zorphyAnnotationConstraint's `selected`
        // line. For a partial overlap (non-empty intersection that is neither
        // the declared line nor the floor) the original emits the narrowed
        // intersection; the mutant would emit the declared string instead. The
        // below-floor test (#2059) cannot catch this: an empty intersection
        // makes both sides emit the declared string, so it passes under the
        // mutant too.
        const partial = Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: ['Result'],
          capabilities: [CapabilityDescriptor(name: 'session')],
          bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
          zorphyAnnotationConstraint: '>=3.11.7 <3.11.10',
        );
        final doc = loadYaml(emitMap(partial)['pubspec.yaml']!) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;

        expect(
          dependencies['zorphy_annotation'],
          '>=3.11.9 <3.11.10',
          reason:
              'a partial overlap between the declared constraint '
              '(>=3.11.7 <3.11.10) and the floor (^3.11.9) emits the narrowed '
              'intersection (>=3.11.9 <3.11.10), not the declared line — the '
              'builtin.op.eq_0 mutant (issue #2383) would emit the declared '
              'string',
        );
      });
    });

    group('issue #2382 — builtin.op.eq_0 survivor on the floor branch', () {
      test('a declared annotation constraint above the floor still emits the '
          'floor constant when intersection == floorConstraint, so the '
          'mutant `!=` cannot fall through to intersection.toString()', () {
        // The survivor flips `if (intersection == floorConstraint)` to `!=`.
        // A declared constraint that is a strict superset of the floor makes
        // the intersection equal the floor, so the correct code takes the
        // floor branch and emits `packageZorphyAnnotationConstraint`; the
        // mutant skips it and falls through to `intersection.toString()`.
        // Distinct input from the clamped '^3.0.0' case above (this one is
        // unbounded above), so the #2382 kill does not depend on it.
        const aboveFloor = Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: ['Result'],
          capabilities: [CapabilityDescriptor(name: 'session')],
          bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
          zorphyAnnotationConstraint: '>=3.0.0',
        );
        final doc = loadYaml(emitMap(aboveFloor)['pubspec.yaml']!) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;

        expect(
          dependencies['zorphy_annotation'],
          packageZorphyAnnotationConstraint,
          reason:
              'issue #2382: when the declared constraint intersects the '
              'floor to exactly the floor, the emitted zorphy_annotation '
              'must be packageZorphyAnnotationConstraint, not the mutant\'s '
              'fall-through intersection.toString()',
        );
      });
    });

    group('an unsatisfiable zorphy_annotation pin is kept verbatim '
        '(forklift #2384)', () {
      test('a declared constraint disjoint from the floor is kept verbatim', () {
        // Mutant `builtin.or_0` (forklift issue #2384) rewrote the selection
        // to `intersection == declared && intersection.isEmpty`, which emits
        // the empty intersection instead of the declared text. A disjoint pin
        // is kept verbatim (issue #770): no emitted constraint satisfies both,
        // and the facade must not contradict its own kernel.
        const disjoint = Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: ['Result'],
          capabilities: [CapabilityDescriptor(name: 'session')],
          bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
          zorphyAnnotationConstraint: '>=4.0.0 <5.0.0',
        );
        final doc = loadYaml(emitMap(disjoint)['pubspec.yaml']!) as YamlMap;
        final dependencies = doc['dependencies'] as YamlMap;

        expect(
          dependencies['zorphy_annotation'],
          '>=4.0.0 <5.0.0',
          reason:
              'a declared constraint disjoint from the floor must be kept '
              'verbatim, not replaced by the empty intersection '
              '(forklift issue #2384)',
        );
      });
    });
  });

  // Forklift issue #2630: the sibling of the emitted companion pubspec
  // (zuraffa_flutter_testing.dart) shares the identical
  // `_zorphyAnnotationConstraint` selection, and its zorphy_annotation tests
  // cover the ==floor and isEmpty branches but not the `== declared && !empty`
  // branch — the branch where the builtin.or_0 (|| -> &&) mutant rewrites the
  // output. '^3.12.0' intersects the '^3.11.9' floor to itself and is not
  // the floor, so the original emits the manifest string verbatim and the
  // mutant emits the canonicalized '>=3.12.0 <4.0.0'.
  group('a declared annotation constraint inside the floor is emitted '
      'verbatim (forklift #2630)', () {
    test('inside the floor: the manifest string, not the canonical '
        'intersection', () {
      const insideFloor = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: ['Result'],
        capabilities: [CapabilityDescriptor(name: 'session')],
        bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
        zorphyAnnotationConstraint: '^3.12.0',
      );
      final doc = loadYaml(emitMap(insideFloor)['pubspec.yaml']!) as YamlMap;
      final dependencies = doc['dependencies'] as YamlMap;
      expect(
        dependencies['zorphy_annotation'],
        '^3.12.0',
        reason:
            'forklift #2630: the == declared branch must emit the manifest '
            'string `^3.12.0` verbatim; the builtin.or_0 mutant (|| -> &&) '
            'falls through to intersection.toString() and emits the '
            'canonicalized `>=3.12.0 <4.0.0`',
      );
    });
  });
}
