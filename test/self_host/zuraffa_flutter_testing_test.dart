// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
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
          'lib/src/testing/zfa_widget_e2e_driver.dart',
          'lib/zuraffa_flutter_testing.dart',
          'test/testing/hydrate_facet_test.dart',
          'test/testing/zfa_e2e_driver_test.dart',
          'test/testing/zfa_flutter_xray_driver_test.dart',
        ]),
      );
    });

    test('the entrypoint exports the API, the widget backend and the VM backend (issue 2001)', () {
      final barrel = emitMap(manifest)['lib/zuraffa_flutter_testing.dart']!;
      expect(barrel, contains("export 'src/testing/zfa_e2e_driver.dart';"));
      // Issue 2001: the in-process flutter_test backend is emitted into
      // lib/src/testing/ and the barrel re-exports it, so the public import
      // `package:zuraffa_flutter/zuraffa_flutter_testing.dart` yields
      // `ZfaWidgetE2eDriver` again (the dev.66 re-emit dropped it).
      expect(
        barrel,
        contains("export 'src/testing/zfa_widget_e2e_driver.dart';"),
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
      )['lib/src/testing/zfa_widget_e2e_driver.dart']!;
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
        // of the strip rather than the stale pre-#1926 expectation.
        final flatXray = xray.replaceAll(RegExp(r'\s+'), ' ');
        expect(
          flatXray,
          contains(r"if (value.startsWith('zfa.')) { return value; }"),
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
}
