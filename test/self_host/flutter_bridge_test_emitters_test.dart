import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The bridge test-library emitters, asserted through the library
/// `flutter_bridge_test_emitters.dart` is a part of: a part is not importable
/// on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('bridge test emitters', () {
    test('every bridge gets its barrel contract test', () {
      final source = emit('ZfaPlatformMenuBar');
      expect(
        source,
        contains(
          "test('ZfaPlatformMenuBar is exported from the zuraffa_flutter barrel'",
        ),
      );
      expect(source, contains('const Type bridge = ZfaPlatformMenuBar;'));
      expect(
        source,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
    });

    test('the emitted test suite declares void main', () {
      final source = emit('ZfaPlatformMenuBar');
      expect(source, contains('void main() {'));
      expect(source, isNot(contains('\nmain() {')));
    });

    test('golden: every emitted probe is pinned byte-for-byte', () {
      for (final name in ManifestReader.kBridges) {
        final fixture = File(
          'test/self_host/fixtures/bridges/${name}_test.golden',
        );
        expect(
          fixture.existsSync(),
          isTrue,
          reason: 'missing golden fixture ${fixture.path}',
        );
        expect(
          emit(name),
          fixture.readAsStringSync(),
          reason:
              '$name test emission drifted from its golden fixture — it pins '
              '`void main()` (strict_top_level_inference, issue #871); '
              'regenerate it only for an intended contract change',
        );
      }
    });

    test('a widgets bridge imports the widgets library', () {
      expect(
        emit('ZfaSignalBuilder'),
        contains("import 'package:flutter/widgets.dart';"),
      );
    });

    test('the flight recorder trigger test uses the kernel clock', () {
      final source = emit('ZfaFlightRecorderTrigger');
      expect(source, contains('clock: const ZfaSystemClock()'));
      expect(source, isNot(contains('package:clock/clock.dart')));
      expect(source, isNot(contains('clock: clock')));
    });

    test('a non-widgets bridge does not import the widgets library', () {
      // Every real bridge is a widget bridge now; a synthetic non-bridge name
      // keeps the guard meaningful.
      expect(
        emit('NotARealBridge'),
        isNot(contains("import 'package:flutter/widgets.dart';")),
      );
    });

    test('only the bridges with a Flutter constructor get a mount test', () {
      expect(
        emit('ZfaSignalBuilder'),
        contains(
          "testWidgets('ZfaSignalBuilder rebuilds when its signal changes'",
        ),
      );
      expect(emit('NotARealBridge'), isNot(contains('testWidgets(')));
    });

    test('the compute builder suite covers input, work and no-op rebuilds', () {
      final source = emit('ZfaComputeBuilder');
      expect(source, contains('InlineComputePool'));
      expect(
        source,
        contains(
          "testWidgets('ZfaComputeBuilder reruns when its input changes'",
        ),
      );
      expect(
        source,
        contains(
          "testWidgets('ZfaComputeBuilder reruns when its work closure changes'",
        ),
      );
      expect(
        source,
        contains(
          "testWidgets('ZfaComputeBuilder does not rerun identical work'",
        ),
      );
    });

    test('the reaction listener covers unmount, async errors and rebuilds', () {
      final source = emit('ZfaReactionListener');
      expect(
        source,
        contains(
          "testWidgets('ZfaReactionListener does not call onRun after unmount'",
        ),
      );
      expect(
        source,
        contains("testWidgets('ZfaReactionListener reports async errors'"),
      );
      expect(
        source,
        contains(
          "testWidgets('ZfaReactionListener does not refire an unchanged intent'",
        ),
      );
      expect(
        source,
        contains("testWidgets('ZfaReactionListener uses an updated context'"),
      );
    });

    test('the app runner imports dart:async for its boot Completer', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains("import 'dart:async';"));
      expect(
        source,
        contains('Completer<Result<ZuraffaBootstrap, AppFailure>>'),
      );
    });

    test('the 8 stub-only bridges emit a behavioral testWidgets mount', () {
      // Issue #2115: these eight bridges previously received only the
      // export-only barrel test. Each must now emit a real testWidgets with a
      // behavioral body, not just `expect(bridge, isNotNull)`.
      const cases = <String, String>{
        'ControlledWidget':
            'ControlledWidget.value renders and rebuilds',
        'ZfaAppLifecycleBridge':
            'ZfaAppLifecycleBridge mounts, calls onPause',
        'ZfaAppVersionGate':
            'ZfaAppVersionGate renders its child while the version is allowed',
        'ZfaFeatureFlagBuilder':
            'ZfaFeatureFlagBuilder renders orElse for a missing flag',
        'ZfaIntentShortcuts':
            'ZfaIntentShortcuts dispatches the bound intent',
        'ZfaPlatformMenuBar':
            'ZfaPlatformMenuBar renders its child above the menu entries',
        'ZfaStoreQueryBuilder':
            'ZfaStoreQueryBuilder renders loading, ready and failed slices',
        'ZfaWindowScope': 'ZfaWindowScope.of exposes the window id',
      };
      for (final entry in cases.entries) {
        final source = emit(entry.key);
        expect(
          source,
          contains('testWidgets('),
          reason: '${entry.key} emits no testWidgets mount',
        );
        expect(
          source,
          contains(entry.value),
          reason: '${entry.key} behavioral body missing from the emission',
        );
      }
    });
  });
}
