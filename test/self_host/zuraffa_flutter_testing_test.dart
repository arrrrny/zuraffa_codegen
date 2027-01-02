// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/version.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';

/// The `zuraffa_flutter` testing-entrypoint emitter (issue #1431).
///
/// The emitter is a pure function of a [Manifest] to the testing surface of
/// `package:zuraffa_flutter`: the entrypoint barrel, the backend-agnostic E2E
/// API, the in-process `flutter_test` backend, the live VM-service backend and
/// the generated suite that runs one E2E function against both. The emitted
/// tree itself is proven by `flutter_bridges_compiles_clean_test` (analyze)
/// and by the generated suite (`flutter test`, run in the zuraffa_flutter
/// checkout); this suite pins what the emitter says and that it is
/// deterministic.
void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.1',
    publicSurface: <String>[],
    capabilities: <CapabilityDescriptor>[],
    bridges: <WidgetBridgeDescriptor>[],
  );

  Map<String, String> emitMap(Manifest m) => {
    for (final op in const ZuraffaFlutterTestingEmitter().emit(m))
      op.path: op.content!,
  };

  /// The E2E driver surface. After the #1865 part split the API lives across
  /// the parent and its four part files, so a member may live in any of them;
  /// assert against the joined surface, not just the parent.
  String e2eDriverSurface(Map<String, String> emitted) => [
    'lib/src/testing/zfa_e2e_driver.dart',
    'lib/src/testing/zfa_e2e_driver_channel.dart',
    'lib/src/testing/zfa_e2e_driver_errors.dart',
    'lib/src/testing/zfa_e2e_driver_model.dart',
    'lib/src/testing/zfa_e2e_driver_store.dart',
  ].map((p) => emitted[p]!).join('\n');

  group('ZuraffaFlutterTestingEmitter', () {
    test('emits the testing entrypoint, both backends and their suite', () {
      final paths = const ZuraffaFlutterTestingEmitter()
          .emit(manifest)
          .map((op) => op.path)
          .toList();
      expect(paths, orderedEquals(<String>[...paths]..sort()));
      expect(
        paths,
        orderedEquals(<String>[
          'lib/src/testing/hydrate_facet.dart',
          'lib/src/testing/zfa_e2e_driver.dart',
          'lib/src/testing/zfa_e2e_driver_channel.dart',
          'lib/src/testing/zfa_e2e_driver_errors.dart',
          'lib/src/testing/zfa_e2e_driver_model.dart',
          'lib/src/testing/zfa_e2e_driver_store.dart',
          'lib/src/testing/zfa_flutter_xray_driver.dart',
          'lib/src/testing/zfa_vm_service_e2e_driver.dart',
          'lib/zuraffa_flutter_testing.dart',
          'test/testing/hydrate_facet_test.dart',
          'test/testing/zfa_e2e_driver_test.dart',
          'test/testing/zfa_flutter_xray_driver_test.dart',
          'test/testing/zfa_widget_e2e_driver.dart',
        ]),
      );
    });

    test('the entrypoint exports the API and the VM backend, not the '
        'flutter_test widget backend (issue 2736)', () {
      final barrel = emitMap(manifest)['lib/zuraffa_flutter_testing.dart']!;
      expect(barrel, contains("export 'src/testing/zfa_e2e_driver.dart';"));
      // Issue 2736: the flutter_test widget backend is emitted under test/
      // and is NOT barrel-exported (a lib/ export would put a
      // flutter_test-backed API in the published package), so the barrel
      // carries only the flutter_test-free surfaces.
      expect(
        barrel,
        isNot(contains("export 'src/testing/zfa_widget_e2e_driver.dart';")),
        reason: 'issue 2736: the barrel must not re-export the widget driver',
      );
      expect(
        barrel,
        contains("export 'src/testing/zfa_vm_service_e2e_driver.dart';"),
      );
    });

    test('the API declares the state plane and the UI plane', () {
      final api = e2eDriverSurface(emitMap(manifest));
      for (final member in <String>[
        'describe',
        'seedStore<T>',
        'queryStore<T>',
        'dispatch',
        'navigate',
        'waitForTaskIdle',
        'abstract interface class ZfaE2eDriver',
        'abstract interface class ZfaE2eUi',
        'Future<ZfaE2eNode> tree',
        'Future<ZfaE2eTreeDiff> diff',
        'Future<ZfaE2eNode> waitFor',
        'Future<String?> readText',
        'Future<void> tap',
        'Future<void> enterText',
        'Future<void> toggle',
        'Future<void> select',
        'Future<void> scrollTo',
        'Future<void> waitIdle',
      ]) {
        expect(api, contains(member), reason: 'the API is missing $member');
      }
    });

    test('the widget backend takes a WidgetTester and in-process probes', () {
      final widget = emitMap(
        manifest,
      )['test/testing/zfa_widget_e2e_driver.dart']!;
      expect(widget, contains('ZfaWidgetE2eDriver('));
      expect(widget, contains('WidgetTester tester'));
      expect(widget, contains('ZfaE2eProbe? probes'));
      expect(widget, contains('extends ZfaE2eChannelDriver'));
    });

    test('the VM backend connects from either URI form', () {
      final vm = emitMap(
        manifest,
      )['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> connect('));
      expect(vm, contains('Uri vmServiceUri'));
      expect(vm, contains('Uri zfaVmServiceWebSocketUri('));
      expect(vm, contains("case 'http':"));
      expect(vm, contains("case 'ws':"));
      expect(vm, contains('selectMainFlutterIsolate'));
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> launch('));
      expect(vm, contains('zfaVmServiceUriFromFlutterRunOutput'));
    });

    test('a timeout carries route, contract ids and pending tasks', () {
      final api = e2eDriverSurface(emitMap(manifest));
      expect(api, contains('final class ZfaE2eTimeout implements Exception'));
      expect(api, contains('final String? route;'));
      expect(api, contains('final List<String> visibleContractIds;'));
      expect(api, contains('final List<String> pendingTasks;'));
      expect(api, contains("'  route: "));
      expect(api, contains("'  visible contractIds: "));
      expect(api, contains("'  pending tasks: "));
    });

    test('the generated suite runs one E2E function against both backends', () {
      final suite = emitMap(manifest)['test/testing/zfa_e2e_driver_test.dart']!;
      expect(suite, contains('Future<void> _runE2eSuite(ZfaE2eDriver driver)'));
      expect(suite, contains('_runE2eSuite(await _widgetBackend(tester));'));
      expect(suite, contains('_runE2eSuite(await _vmBackend(tester));'));
      expect(
        suite,
        contains('ZfaVmServiceE2eDriver.withClient(_FakeVmClient('),
      );
    });

    test('no emitted driver waits with Future.delayed', () {
      emitMap(manifest).forEach((path, content) {
        expect(
          content,
          isNot(contains('Future.delayed')),
          reason:
              '$path waits on wall-clock time; the driver waits deterministically '
              '(pumping frames, or an app-side wait extension)',
        );
      });
    });

    test('every emitted Dart file parses and carries the proof.v2 header', () {
      emitMap(manifest).forEach((path, content) {
        if (content.startsWith('part of ')) {
          // Part files carry no GENERATED header of their own — the parent
          // library holds the proof.v2 provenance (issue #1865 part split).
          // They are fragments of the parent and must still parse.
          expect(
            parseString(
              content: content,
              throwIfDiagnostics: false,
            ).errors.isEmpty,
            isTrue,
            reason: '$path does not parse',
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
        expect(
          parseString(
            content: content,
            throwIfDiagnostics: false,
          ).errors.isEmpty,
          isTrue,
          reason: '$path does not parse',
        );
      });
    });

    test('emission is byte-deterministic', () {
      expect(emitMap(manifest), emitMap(manifest));
    });

    group('the xray driver and the facet (issue #1709)', () {
      test('the barrel exports the driver and the facet', () {
        final barrel = emitMap(manifest)['lib/zuraffa_flutter_testing.dart']!;
        expect(
          barrel,
          contains("export 'src/testing/zfa_flutter_xray_driver.dart';"),
        );
        expect(barrel, contains("export 'src/testing/hydrate_facet.dart';"));
      });

      test('ZfaFlutterXrayDriver is a release-guarded widget walker + gesture injector', () {
        final xray = emitMap(
          manifest,
        )['lib/src/testing/zfa_flutter_xray_driver.dart']!;
        for (final member in <String>[
          'final class ZfaFlutterXrayDriver',
          'WidgetsBinding.instance.rootElement',
          'EditableTextState',
          'Future<void> tap(',
          'Future<void> longPress(',
          'Future<void> enterText(',
          'Future<void> scrollIntoView(',
          'Future<void> waitIdle(',
          'kReleaseMode',
        ]) {
          expect(
            xray,
            contains(member),
            reason: 'the driver is missing $member',
          );
        }
      });

      test(
        'HydrateFacet is a durable task named HydrateFacet with facet identity',
        () {
          final facet = emitMap(
            manifest,
          )['lib/src/testing/hydrate_facet.dart']!;
          for (final member in <String>[
            'class HydrateFacet',
            '@ZfaDurableTask',
            "'HydrateFacet'",
            'String facetId',
            'int configVersion',
            'ZfaTask<',
            'extractIdentity',
          ]) {
            expect(
              facet,
              contains(member),
              reason: 'the facet is missing $member',
            );
          }
        },
      );
    });

    group('issue #1860 — ZfaFlutterXrayDriver emitter alignment', () {
      test(
        'the emitted driver dispatches by hit test, never handlePointerEvent',
        () {
          final xray = emitMap(
            manifest,
          )['lib/src/testing/zfa_flutter_xray_driver.dart']!;
          expect(
            xray,
            isNot(contains('handlePointerEvent')),
            reason:
                '#1860: synthetic taps must not route through '
                'WidgetsBinding.handlePointerEvent',
          );
          expect(
            xray,
            contains('hitTestInView'),
            reason: '#1860: needs direct hit-test dispatch',
          );
          expect(
            xray,
            contains('mouseTracker.updateWithEvent'),
            reason: '#1860: the mouse tracker must be updated per event',
          );
          expect(
            xray,
            contains('FlutterError.reportError'),
            reason: '#1860: per-target handleEvent must be wrapped',
          );
        },
      );

      test('PointerUpEvent releases with buttons: 0 and longPress holds the '
          'real timeout', () {
        final xray = emitMap(
          manifest,
        )['lib/src/testing/zfa_flutter_xray_driver.dart']!;
        expect(
          xray,
          contains('buttons: 0'),
          reason: '#1860: PointerUpEvent must carry buttons: 0',
        );
        expect(
          xray,
          contains('kPrimaryButton'),
          reason: '#1860: PointerDownEvent should use kPrimaryButton',
        );
        expect(
          xray,
          contains('kLongPressTimeout'),
          reason: '#1860: longPress must hold kLongPressTimeout, not 3 frames',
        );
      });

      test('_contractIdOf accepts contract:, zfa: and zfa. prefixes', () {
        final xray = emitMap(
          manifest,
        )['lib/src/testing/zfa_flutter_xray_driver.dart']!;
        expect(xray, contains("startsWith('contract:')"));
        expect(xray, contains("startsWith('zfa:')"));
        expect(xray, contains("startsWith('zfa.')"));
        expect(xray, contains("substring('zfa:'.length)"));
        // #1926: the 'zfa.' prefix is preserved in its canonical dotted form,
        // not stripped — the unconditional strip was the #1926 bug, enforced
        // in the sibling suite. Assert the preserving branch and its absence
        // of the strip rather than the stale pre-#1926 expectation. The
        // emitting branch carries an explanatory comment, so match the full
        // whitespace-flattened form.
        final flatXray = xray.replaceAll(RegExp(r'\s+'), ' ');
        expect(
          flatXray,
          contains(
            r"if (value.startsWith('zfa.')) { return value; // already-qualified "
            r'zfa. — preserve verbatim, never double-prefix }',
          ),
        );
        expect(
          flatXray,
          isNot(contains(r"return value.substring('zfa.'.length);")),
        );
      });
    });

    test('issue #1940: no emitted suite carries a lint-suppression ignore '
        'and both import the current Material API', () {
      // The emitted suites used `package:flutter/material.dart`, deprecated by
      // Flutter 3.50 in favor of `package:material_ui/material_ui.dart`; the
      // workaround ignore is gone, so the emitter must import material_ui.
      final emitted = emitMap(manifest);
      emitted.forEach((path, content) {
        expect(
          content,
          isNot(contains('// ignore')),
          reason: '$path emits a lint-suppression ignore (ZFA014)',
        );
      });
      for (final suite in const <String>[
        'test/testing/zfa_e2e_driver_test.dart',
        'test/testing/zfa_flutter_xray_driver_test.dart',
      ]) {
        final content = emitted[suite]!;
        expect(
          content,
          contains("import 'package:material_ui/material_ui.dart';"),
          reason: '$suite must import the current Material UI library',
        );
        expect(
          content,
          isNot(contains("import 'package:flutter/material.dart';")),
          reason: '$suite must not import the deprecated flutter/material.dart',
        );
      }
    });

    test(
      'issue #2422: the facade parent is emitted at the canonical apiPath',
      () {
        // Mutation-survivor #2422: `apiPath` was a dead constant — the emitter
        // hardcoded the same path in `_apiFiles`, so a mutant corrupting the
        // constant passed the suite silently. The facade parent is emitted from
        // `apiPath` and pinned here: a mutant that changes the constant, or
        // decouples the emitter from it, fails this test.
        const canonical = 'lib/src/testing/zfa_e2e_driver.dart';
        expect(
          ZuraffaFlutterTestingEmitter.apiPath,
          canonical,
          reason: 'apiPath is the single source of truth for the facade parent',
        );
        final emitted = emitMap(manifest);
        expect(
          emitted.keys,
          contains(canonical),
          reason: 'the facade parent must be emitted at its canonical path',
        );
        // The parent is the library that declares the part siblings — not one
        // of the part files, whose bodies open with `part of`.
        expect(
          emitted[canonical],
          contains("part 'zfa_e2e_driver.zorphy.dart';"),
          reason: 'the emitted parent must be the parent library, not a part',
        );
      },
    );
  });

  group('issue 2079: the companion package', () {
    Map<String, String> companionMap(Manifest m) => {
      for (final op
          in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(m))
        op.path: op.content!,
    };

    test(
      'issue #2629: the companion selects the intersection, not the declared '
      'constraint, on a partial overlap',
      () {
        // Mutation-survivor #2629: `builtin.op.eq_0` flipped
        // `intersection == declared` to `!=` in
        // _companionZorphyAnnotationConstraint (lib/src/self_host/
        // zuraffa_flutter_testing.dart:172) and the suite passed, so no test
        // exercised a non-empty intersection that is neither the declared
        // constraint nor the floor. The sibling emitter guards the identical
        // mutant (issue #2383, "a partial overlap emits the intersection
        // itself"); the testing file's companion pubspec did not. A declared
        // `>=3.0.0 <3.20.0` against the floor `^3.11.8` partially overlaps:
        // the intersection `>=3.11.8 <3.20.0` is non-empty and neither side,
        // so the fixed emitter emits the narrowed intersection and the
        // `==`→`!=` mutant would emit the raw declared string.
        const declared = '>=3.0.0 <3.20.0';
        final manifest = Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: <String>[],
          capabilities: <CapabilityDescriptor>[],
          bridges: <WidgetBridgeDescriptor>[],
          zorphyAnnotationConstraint: declared,
        );
        final dependencies =
            (loadYaml(companionMap(manifest)['pubspec.yaml']!)
                    as YamlMap)['dependencies']
                as YamlMap;
        expect(
          dependencies['zorphy_annotation'],
          '>=3.11.8 <3.20.0',
          reason:
              'issue #2629: a partial overlap between the declared '
              'constraint (>=3.0.0 <3.20.0) and the floor (^3.11.8) emits the '
              'narrowed intersection (>=3.11.8 <3.20.0), not the declared '
              'line — the builtin.op.eq_0 mutant (==→!=) would emit the '
              'declared string',
        );
        expect(
          dependencies['zorphy_annotation'],
          isNot(declared),
          reason:
              'fixture must be discriminating: the emitted value must not '
              'be the raw declared constraint',
        );
      },
    );

    test(
      'the companion pubspec is a dev-only package carrying the backends',
      () {
        final doc =
            loadYaml(companionMap(manifest)['pubspec.yaml']!) as YamlMap;
        expect(doc['name'], 'zuraffa_flutter_testing');
        final deps = doc['dependencies'] as YamlMap;
        final dev = doc['dev_dependencies'] as YamlMap;
        // The live backend's transport is a regular dependency: the
        // companion's published lib/ imports vm_service (issue 2079).
        expect(deps.keys, containsAll(['flutter', 'zuraffa_core']));
        expect(deps['flutter'], {'sdk': 'flutter'});
        // Issue 2736: flutter_test is a DEV dependency — the in-process
        // backend is emitted under test/, never the published lib/ — so it
        // is not a production dependency (the manifest-check gate and pub
        // publish both reject it there).
        expect(
          deps.containsKey('flutter_test'),
          isFalse,
          reason:
              'issue 2736: flutter_test must not be a production dependency',
        );
        expect(
          dev['flutter_test'],
          {'sdk': 'flutter'},
          reason:
              'issue 2736: the companion pays flutter_test in dev_dependencies',
        );
        expect(
          deps['vm_service'],
          '^15.4.0',
          reason:
              'issue 2079: the companion pays vm_service for the live '
              'backend',
        );
        expect(
          deps.containsKey('zuraffa'),
          isFalse,
          reason: 'the companion depends on zuraffa_core, never the umbrella',
        );
        expect(
          dev.keys,
          containsAll([
            'build_runner',
            'zorphy',
            'material_ui',
            'flutter_lints',
          ]),
          reason:
              'the companion builds the zfa_e2e_driver.zorphy.dart part '
              '(#1998) and runs the material_ui suites (#1940)',
        );
        // No tool-time package is a runtime dependency of the companion.
        for (final tool in ['analyzer', 'code_builder', 'dart_style', 'args']) {
          expect(
            deps.keys,
            isNot(contains(tool)),
            reason: 'the companion must not depend on tool-time package $tool',
          );
        }
      },
    );

    test('a declared constraint covering the annotation floor still pins the floor (#2627)', () {
      // Issue #2627: the mutation gate kept a `builtin.if_0` survivor at
      // lib/src/self_host/zuraffa_flutter_testing.dart:169 — the
      // `if (intersection == floorConstraint)` early return. A manifest
      // declaring a broader constraint that still covers the floor must
      // emit the canonical floor; the inverted condition would emit the
      // intersection as a range instead.
      const broader = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: <String>[],
        capabilities: <CapabilityDescriptor>[],
        bridges: <WidgetBridgeDescriptor>[],
        zorphyAnnotationConstraint: '^3.0.0',
      );
      final doc = loadYaml(companionMap(broader)['pubspec.yaml']!) as YamlMap;
      expect(
        doc['dependencies']['zorphy_annotation'],
        packageZorphyAnnotationConstraint,
        reason:
            'issue #2627: a declared constraint covering the floor pins the '
            'floor, so the inverted branch cannot emit the intersection',
      );
    });

    test('the companion widget driver imports the companion barrel, not the '
        'facade, and lives under test/ (#2736)', () {
      final files = companionMap(manifest);
      final widget = files['test/testing/zfa_widget_e2e_driver.dart']!;
      expect(
        widget,
        contains(
          'package:zuraffa_flutter_testing/zuraffa_flutter_testing.dart',
        ),
        reason:
            'issue 2736: the widget driver must import the companion barrel',
      );
      expect(
        widget,
        isNot(contains('package:zuraffa_flutter/zuraffa_flutter_testing.dart')),
        reason:
            'issue 2736: the widget driver must not import the facade barrel',
      );
      expect(
        files.containsKey('lib/src/testing/zfa_widget_e2e_driver.dart'),
        isFalse,
        reason: 'issue 2736: the widget driver is not emitted into lib/',
      );
      expect(
        files['lib/zuraffa_flutter_testing.dart'],
        isNot(contains("export 'src/testing/zfa_widget_e2e_driver.dart';")),
        reason: 'issue 2736: the barrel must not re-export the widget driver',
      );
    });

    test('every companion file is repointed to the companion identity', () {
      final files = companionMap(manifest);
      for (final entry in files.entries) {
        if (!entry.key.endsWith('.dart')) continue;
        if (entry.value.contains('part of ')) continue;
        // Part files carry no proof.v2 header and no package URI of their own;
        // the parent files carry the header and get repointed.
        expect(
          entry.value,
          contains('package:zuraffa_flutter_testing'),
          reason: '${entry.key} does not name the companion identity',
        );
        expect(
          entry.value,
          isNot(contains('package:zuraffa_flutter/')),
          reason: '${entry.key} still imports the facade package',
        );
      }
    });

    test(
      'the companion uses the #1998 codec and never the removed factory',
      () {
        final all = companionMap(manifest).values.join('\n');
        expect(
          all,
          contains('ZfaE2eWireCodec.treeDiffBetween'),
          reason: 'issue #1998: the companion must use the replacement codec',
        );
        expect(
          all,
          isNot(contains('ZfaE2eTreeDiff.between(')),
          reason:
              'issue #1998: the companion must not call the removed factory',
        );
      },
    );

    test('every companion runtime dependency is imported and every import is '
        'declared', () {
      final files = companionMap(manifest);
      final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final runtimeDeps = (doc['dependencies'] as YamlMap).keys.cast<String>();
      final declared = <String>{
        ...runtimeDeps,
        ...((doc['dev_dependencies'] as YamlMap).keys.cast<String>()),
        doc['name'] as String,
      };
      final dartSources = files.entries
          .where((e) => e.key.endsWith('.dart'))
          .map((e) => e.value)
          .join('\n');

      for (final dep in runtimeDeps) {
        expect(
          dartSources.contains('package:$dep/'),
          isTrue,
          reason:
              'companion runtime dependency "$dep" is declared but no '
              'emitted file imports it (issue #417)',
        );
      }
      for (final match in RegExp(
        r'package:([a-z0-9_]+)/',
      ).allMatches(dartSources)) {
        expect(
          declared,
          contains(match.group(1)),
          reason:
              'companion imports package:${match.group(1)}/ but the pubspec '
              'declares neither a dependency nor a dev dependency for it',
        );
      }
    });

    test('issue #2628: a declared annotation constraint above the floor emits '
        'the floor constant when intersection == floorConstraint, so the '
        'builtin.op.eq_0 mutant `!=` cannot fall through to '
        'intersection.toString()', () {
      // The survivor flips `if (intersection == floorConstraint)` to `!=`
      // (lib/src/self_host/zuraffa_flutter_testing.dart:169). A declared
      // constraint that is a strict superset of the floor makes the
      // intersection equal the floor, so the correct code takes the floor
      // branch and emits `packageZorphyAnnotationConstraint`; the mutant
      // skips it and falls through to `intersection.toString()`, which the
      // companion pubspec would emit verbatim. A partial overlap (the
      // issue #2382 input on the emitter path) leaves intersection != floor
      // and so never reaches this branch — the floor-branch case is what
      // kills the flip on the companion path.
      const aboveFloor = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: <String>[],
        capabilities: <CapabilityDescriptor>[],
        bridges: <WidgetBridgeDescriptor>[],
        zorphyAnnotationConstraint: '>=3.0.0',
      );
      final doc =
          loadYaml(companionMap(aboveFloor)['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;
      expect(
        deps['zorphy_annotation'],
        packageZorphyAnnotationConstraint,
        reason:
            'issue #2628: when the declared constraint intersects the '
            'floor to exactly the floor, the emitted companion '
            'zorphy_annotation must be packageZorphyAnnotationConstraint, '
            'not the mutant\'s fall-through intersection.toString()',
      );
    });
  });

  // Forklift issue #2630: the mutant `builtin.or_0` rewrote
  // ZuraffaFlutterTestingEmitter._companionZorphyAnnotationConstraint's
  // `||` to `&&`, and this emitter emitted no assertion on
  // zorphy_annotation at all — so the mutant passed every test. Two inputs
  // kill it, because they are the two branches where `||` and `&&` differ:
  //
  // - declared inside the floor ('^3.12.0' vs the '^3.11.8' floor): the
  //   intersection equals the declared constraint and is not empty, so the
  //   original emits the manifest string verbatim ('^3.12.0') and the mutant
  //   falls through to the canonicalized intersection
  //   ('>=3.12.0 <4.0.0');
  // - declared disjoint from the floor ('>=4.0.0 <5.0.0'): the intersection
  //   is empty, so the original keeps the manifest string and the mutant
  //   emits the empty intersection ('<empty>').
  group('the companion pubspec keeps the zorphy_annotation policy verbatim '
      '(forklift #2630)', () {
    Map<String, String> companionMap(Manifest m) => {
      for (final op
          in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(m))
        op.path: op.content!,
    };

    test('a declared constraint inside the floor is emitted verbatim '
        '(the == declared branch builtin.or_0 rewrites)', () {
      // '^3.12.0' intersects the '^3.11.8' floor to itself and is not the
      // floor, so the original takes the `== declared` branch and emits the
      // manifest string; the mutant takes the fall-through and emits
      // '>=3.12.0 <4.0.0'.
      final m = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result'],
        capabilities: const [],
        bridges: const [],
        zorphyAnnotationConstraint: '^3.12.0',
      );
      final doc = loadYaml(companionMap(m)['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;
      expect(
        deps['zorphy_annotation'],
        '^3.12.0',
        reason:
            'forklift #2630: a declared constraint inside the floor must be '
            'emitted verbatim; the builtin.or_0 mutant (|| -> &&) falls '
            'through to intersection.toString() and emits the canonicalized '
            "'>=3.12.0 <4.0.0'",
      );
    });

    test('a declared constraint disjoint from the floor is kept verbatim '
        '(the isEmpty branch builtin.or_0 rewrites)', () {
      // Disjoint from the '^3.11.8' floor: the intersection is empty, so
      // the original keeps the manifest string; the mutant emits '<empty>'.
      final m = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result'],
        capabilities: const [],
        bridges: const [],
        zorphyAnnotationConstraint: '>=4.0.0 <5.0.0',
      );
      final doc = loadYaml(companionMap(m)['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;
      expect(
        deps['zorphy_annotation'],
        '>=4.0.0 <5.0.0',
        reason:
            'forklift #2630: a disjoint pin is kept verbatim, not replaced '
            'by the empty intersection the builtin.or_0 mutant emits',
      );
    });

    test('the companion pubspec pins zuraffa_core to the next major, never the '
        'previous one (mutation survivor #2626)', () {
      final doc = loadYaml(companionMap(manifest)['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;
      // The emitted range is '>=$coreVersion <${major + 1}.0.0'. The key
      // alone is not enough: a mutant lowering the upper bound to the
      // previous major still keeps 'zuraffa_core' and passes every
      // key-only assertion. Pin the VALUE: 8.0.0-dev.1 must yield
      // '<9.0.0', never '<7.0.0'.
      expect(
        deps['zuraffa_core'],
        '>=8.0.0-dev.1 <9.0.0',
        reason:
            'the companion must pin zuraffa_core to <major+1.0.0; a '
            '<major-1.0.0 upper bound would admit a breaking downgrade '
            '(mutation survivor #2626)',
      );
    });
  });

  group('issue 2736: the flutter_test backend is test-only, not published', () {
    Map<String, String> companionFiles(Manifest m) => {
      for (final op
          in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(m))
        op.path: op.content!,
    };

    test('the companion pubspec pays flutter_test as a DEV dependency, not a '
        'production one (#2736)', () {
      final doc =
          loadYaml(companionFiles(manifest)['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;
      final dev = doc['dev_dependencies'] as YamlMap;
      expect(
        deps.containsKey('flutter_test'),
        isFalse,
        reason:
            'issue 2736: flutter_test must not be a production dependency of '
            'the companion — the manifest-check gate rejects it there and '
            'pub publish would reject any lib/ import of it',
      );
      expect(
        dev['flutter_test'],
        {'sdk': 'flutter'},
        reason:
            'issue 2736: flutter_test is a dev dependency — the in-process '
            'backend lives under test/, not the published lib/',
      );
    });

    test('no published companion lib/ file imports flutter_test (#2736)', () {
      final files = companionFiles(manifest);
      for (final entry in files.entries.where(
        (e) => e.key.startsWith('lib/'),
      )) {
        expect(
          entry.value.contains('package:flutter_test/flutter_test.dart'),
          isFalse,
          reason:
              'issue 2736: published lib/${entry.key} must not import '
              'flutter_test; the flutter_test backend is emitted under test/',
        );
      }
    });

    test('the entrypoint barrel does not re-export the flutter_test driver '
        'and the driver lives under test/ (#2736)', () {
      final files = companionFiles(manifest);
      expect(
        files['lib/zuraffa_flutter_testing.dart'],
        isNot(contains("export 'src/testing/zfa_widget_e2e_driver.dart';")),
        reason:
            'issue 2736: the barrel must not re-export the flutter_test-'
            'backed driver from lib/',
      );
      expect(
        files.containsKey('test/testing/zfa_widget_e2e_driver.dart'),
        isTrue,
        reason:
            'issue 2736: the flutter_test driver is emitted under test/, '
            'outside the published lib/',
      );
      expect(
        files.containsKey('lib/src/testing/zfa_widget_e2e_driver.dart'),
        isFalse,
        reason: 'issue 2736: the driver must not be emitted into lib/',
      );
    });

    test('the generated suite reaches the widget driver directly, not through '
        'a lib/ barrel export (#2736)', () {
      final suite = companionFiles(
        manifest,
      )['test/testing/zfa_e2e_driver_test.dart']!;
      expect(
        suite,
        contains("import 'zfa_widget_e2e_driver.dart';"),
        reason:
            'issue 2736: once the barrel no longer exports the driver, the '
            'generated suite must import it directly (co-located in test/)',
      );
      expect(
        suite,
        contains('ZfaWidgetE2eDriver'),
        reason: 'issue 2736: the suite still exercises the widget backend',
      );
    });
  });
}
