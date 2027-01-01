import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The per-bridge Flutter widget emitters (issue #489).
///
/// Every Layer 3 bridge is a real contract over the kernel's public API, not
/// the identical pass-through it used to emit: each constructor takes
/// `super.key`, and each widget names the runtime types its contract needs.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('flutterBridgeLibrary', () {
    test('every standard bridge emits a parseable library', () {
      for (final name in ManifestReader.kBridges) {
        final source = emit(name);
        final result = parseString(content: source, throwIfDiagnostics: false);
        expect(
          result.errors,
          isEmpty,
          reason: '$name does not parse:\n$source',
        );
      }
    });

    test('every bridge constructor takes super.key', () {
      for (final name in ManifestReader.kBridges) {
        expect(
          emit(name),
          contains('super.key'),
          reason:
              '$name must accept super.key (use_key_in_widget_constructors)',
        );
      }
    });

    test('each bridge emits its real contract, not a pass-through', () {
      final expected = <String, List<String>>{
        'ZfaSignalBuilder': [
          'ZfaEffect',
          'ZfaSignalLeakDetector',
          'didUpdateWidget',
          'dispose',
        ],
        'ControlledWidget': [
          'ZfaController',
          'InheritedWidget',
          'dispatch',
          'dispose',
        ],
        'CleanView': ['AsyncSlice', 'AsyncSliceReady', 'ZfaContext'],
        'ZuraffaAppRunner': ['ZuraffaBootstrap', 'ZfaContainer', 'Result'],
        'FlutterUncaughtErrorBridge': [
          'FlutterError.onError',
          'PlatformDispatcher.instance.onError',
          'AppFailure',
        ],
        'ZfaScope': ['InheritedWidget', 'maybeOf', 'updateShouldNotify'],
        'ZfaAppLifecycleBridge': [
          'AppLifecycleListener',
          'AppExitResponse',
          'ZuraffaBootstrap',
          'onExitRequested',
        ],
        'ZfaStoreQueryBuilder': [
          'ZfaStoreAdapter',
          '.watch(',
          'AsyncSlice',
          'StreamSubscription',
        ],
        'ZfaTaskProgressBuilder': [
          'ZfaTaskStorage',
          'listIncompleteTasks',
          'Timer',
          'ZfaTaskProgress',
        ],
        'ZfaSyncStatusBuilder': [
          'ZfaSyncOutbox',
          'onEnqueued',
          'lastConflicts',
          'ZfaSyncStatus',
        ],
        'ZfaReactionListener': [
          'ZfaReactionBus',
          'ZfaEffect',
          'ZfaSignal',
          '.run(',
        ],
        'ZfaFormField': ['FieldViolation', 'ZfaViolationScope', 'matches'],
        'ZfaPlatformMenuBar': [
          'PlatformMenuBar',
          'PlatformMenu',
          'PlatformMenuItem',
          'ZfaMenuEntry',
        ],
        'ZfaIntentShortcuts': [
          'CallbackShortcuts',
          'ControlledWidget.dispatch',
          'ShortcutActivator',
        ],
        'ZfaWindowScope': [
          'InheritedWidget',
          'ZfaContainer',
          'windowId',
          'profileId',
        ],
        'ZfaMarketScope': [
          'InheritedWidget',
          'ZfaMarketContext',
          'maybeOf',
          'updateShouldNotify',
        ],
        'ZfaConnectivityBanner': [
          'ZfaConnectivityService',
          'ZfaConnectivityState',
          'ZfaEffect',
          'isOnline',
        ],
        'ZfaFeatureFlagBuilder': [
          'FeatureFlagService',
          'watchFlag',
          'ZfaEffect',
        ],
        'ZfaAppVersionGate': [
          'AppVersionGateService',
          'watchStatus',
          'blocksApp',
          'messageKeyFor',
        ],
        'ZfaFlightRecorderTrigger': [
          'ZfaFlightRecorder',
          'FlutterError.onError',
          'recordFailure',
          'traceId',
        ],
        'ZfaComputeBuilder': [
          'ZfaComputePool',
          'FutureBuilder',
          'AsyncSnapshot',
          'ZfaContext',
        ],
      };
      expect(
        expected.keys.toSet(),
        ManifestReader.kBridges.toSet(),
        reason: 'every standard bridge needs a contract assertion here',
      );
      expected.forEach((name, markers) {
        final source = emit(name);
        for (final marker in markers) {
          expect(source, contains(marker), reason: '$name is missing $marker');
        }
      });
    });

    test('every bridge emits a distinct contract', () {
      final sources = <String>{
        for (final name in ManifestReader.kBridges) emit(name),
      };
      expect(
        sources.length,
        ManifestReader.kBridges.length,
        reason:
            'the issue this pins: every bridge used to emit the same '
            'pass-through body',
      );
    });

    test('an unknown bridge falls back to a keyed pass-through', () {
      final source = emit('FutureBridge');
      expect(source, contains('class FutureBridge'));
      expect(source, contains('super.key'));
      expect(source, contains('final WidgetBuilder builder'));
      expect(source, contains('builder(context)'));
    });

    test('emission is byte-deterministic', () {
      for (final name in ManifestReader.kBridges) {
        expect(emit(name), emit(name));
      }
    });

    test('golden: every bridge is pinned byte-for-byte', () {
      for (final name in ManifestReader.kBridges) {
        final fixture = File('test/self_host/fixtures/bridges/$name.golden');
        expect(
          fixture.existsSync(),
          isTrue,
          reason: 'missing golden fixture ${fixture.path}',
        );
        expect(
          emit(name),
          fixture.readAsStringSync(),
          reason:
              '$name drifted from its golden fixture — regenerate it only for '
              'an intended contract change',
        );
      }
    });
  });

  /// The lifecycle, ownership and rebuild defects issue #554 fixes in the
  /// emitted bridges. Each assertion names the emitted contract, not the
  /// generator's internals.
  group('bridge hardening (issue #554)', () {
    test('ZfaScope is a typed InheritedWidget with of/maybeOf', () {
      final source = emit('ZfaScope');
      expect(
        source,
        contains('class ZfaScope<T extends Object> extends InheritedWidget'),
      );
      expect(source, contains('final T value;'));
      expect(
        source,
        contains('static S of<S extends Object>(BuildContext context)'),
      );
      expect(
        source,
        contains('static S? maybeOf<S extends Object>(BuildContext context)'),
      );
      expect(source, contains('return oldWidget.value != value;'));
      expect(source, contains('FlutterError('));
    });

    test('ControlledWidget splits create (owned) from value (external)', () {
      final source = emit('ControlledWidget');
      expect(source, contains('const ControlledWidget.create('));
      expect(source, contains('const ControlledWidget.value('));
      expect(source, contains('_ownsController'));
      // .value never disposes the parent's controller.
      expect(source, contains('if (_ownsController)'));
      expect(source, contains('CleanView.of(context)'));
    });

    test('CleanView inherits an ancestor scope instead of re-minting root', () {
      final source = emit('CleanView');
      expect(
        source,
        contains('dependOnInheritedWidgetOfExactType<_ZfaContextScope>()'),
      );
      // The fallback root is owned by each mounted element, not shared
      // app-wide: one static root collapsed every fallback dispatch into the
      // same trace identity and cancellation token.
      expect(
        source,
        contains('class _CleanViewState<T> extends State<CleanView<T>>'),
      );
      expect(
        source,
        contains('final ZfaContext _rootContext = ZfaContext.root();'),
      );
      expect(source, isNot(contains('static final ZfaContext _rootContext')));
      expect(
        source,
        isNot(contains('context: this.context ?? ZfaContext.root()')),
      );
    });

    test('ZuraffaAppRunner guards builder/router and disposes on retry', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains('assert(builder != null || router != null)'));
      expect(source, contains('VoidCallback'));
      expect(source, contains('_retry'));
      expect(
        source,
        contains('_pendingDispose = _disposeBootstrap(bootstrap);'),
        reason: 'a retry must track the previous bootstrap disposal',
      );
      expect(source, contains('await pending;'));
      expect(source, contains('widget.builder!(context, bootstrap)'));
    });

    test(
      'ZuraffaAppRunner routes the X-Ray lifecycle through the release seam',
      () {
        final source = emit('ZuraffaAppRunner');
        expect(
          source,
          contains('package:flutter/foundation.dart'),
          reason: 'the default guard reads the const kReleaseMode',
        );
        // Finding 9: the seam defaults to !kReleaseMode, so a release build
        // (no seam) runs no attach/detach, and the calls are behind the seam
        // rather than a bare assert.
        expect(
          source,
          contains(
            'return widget.xrayLifecycleEnabled?.call() ?? !kReleaseMode;',
          ),
          reason: 'the default must remain the kReleaseMode guard',
        );
        expect(source, contains('if (_xrayActive())'));
        expect(
          source,
          isNot(contains('assert(() {\n      widget.xrayRegistrar')),
        );
        expect(
          source,
          isNot(contains('widget.xrayRegistrar?.attach();')),
          reason: 'the direct attach is gone; attach goes through the helper',
        );
        expect(source, contains('_attachXray(widget.xrayRegistrar);'));
        expect(source, contains('_detachXray(_attachedRegistrar);'));
      },
    );

    test('ZfaSignalBuilder allocates the leak detector only under asserts', () {
      final source = emit('ZfaSignalBuilder');
      expect(source, contains('assert(() {'));
      expect(source, contains('ZfaSignalLeakDetector? _leaks'));
      expect(source, contains('_leaks = ZfaSignalLeakDetector();'));
    });

    test('ZfaSignalBuilder names the debug-only leakDetector contract', () {
      final source = emit('ZfaSignalBuilder');
      expect(source, contains('leakDetector() is debug/test-only'));
      expect(source, contains('throw StateError('));
      expect(source, isNot(contains('return _leaks!;')));
    });

    test(
      'ControlledWidget creates its controller in didChangeDependencies',
      () {
        final source = emit('ControlledWidget');
        expect(source, contains('void didChangeDependencies()'));
        expect(source, contains('if (_created || widget.create == null)'));
        expect(source, contains('_created = true;'));
        // initState must not create from context: inherited lookups are
        // forbidden there, so it only binds the borrowed-controller case.
        expect(source, contains('if (widget.create == null) {'));
      },
    );

    test('ZuraffaAppRunner routes a stale bootstrap disposal through _disposeBootstrap', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains('final stale = result.valueOrNull;'));
      expect(source, contains('await _disposeBootstrap(stale);'));
      expect(
        source,
        isNot(contains('await result.valueOrNull?.dispose();')),
        reason: 'the unguarded stale dispose must be gone',
      );
    });
  });

  /// The five bridge defects issue #740 confirms against the emitted runtime.
  /// Each assertion pins the emitted contract, not the generator's internals.
  group('bridge hardening (issue #740)', () {
    test('ZfaSignalBuilder guards setState behind mounted', () {
      final source = emit('ZfaSignalBuilder');
      // The mounted guard is the after-unmount safety: a signal notification
      // after unmount must not rebuild. The rebuild itself is unconditional
      // (no `_started` gate): that gate was ineffective — the redundant read
      // was its de-facto rebuild trigger, and it skipped the first change
      // once the read was removed (#2540) — so #2540 removes it and rebuilds
      // on every notification. The mounted safety guard is preserved.
      expect(
        source,
        contains(
          'if (!mounted) {\n      return;\n    }\n'
          '    // Track the source inside the effect so ZfaEffect re-subscribes to it\n'
          '    // (issue #2665): the read closure lives on the widget, so read it via\n'
          '    // the widget; without this read the effect has no dependencies and\n'
          '    // later signal writes leave the widget stale until another rebuild.\n'
          '    widget._read();\n'
          '    _rebuild();',
        ),
        reason:
            'a signal notification after unmount must not setState/rebuild; '
            'the effect re-subscribes by reading the source via widget._read() '
            '(issue #2665 defect 2)',
      );
      expect(source, isNot(contains('if (_started)')));
      expect(
        source,
        isNot(contains('_read(); // track the source inside the effect')),
        reason:
            'the effect must read via widget._read() (the closure lives on '
            'the widget), not a bare state _read() (#2665 defect 2)',
      );
    });

    test('ControlledWidget guards setState behind mounted', () {
      final source = emit('ControlledWidget');
      expect(
        source,
        contains('if (!mounted) {\n      return;\n    }\n    if (_started)'),
        reason: 'a controller notification after unmount must not setState',
      );
    });

    test('ZuraffaAppRunner stamps a generation on every run', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains('final generation = ++_generation;'));
      expect(
        source,
        contains('if (!mounted || generation != _generation)'),
        reason: 'a superseded boot must dispose its bootstrap, not publish it',
      );
      expect(
        source,
        contains('_pendingDispose = _disposeBootstrap(bootstrap);'),
        reason: 'dispose() must keep the bootstrap disposal future trackable',
      );
    });

    test('ZfaComputeBuilder cancels its per-run child context', () {
      final source = emit('ZfaComputeBuilder');
      expect(source, contains('ZfaContext? _context;'));
      expect(
        source,
        contains('context?.cancellation.cancel('),
        reason: 'a superseded or unmounted run must be cancelled',
      );
      expect(
        source,
        contains('parent.child()'),
        reason: 'the run derives a child, never the ambient context itself',
      );
      expect(
        source,
        contains('ZfaContext.root()'),
        reason: 'a run without an ambient context still needs a token',
      );
      expect(source, contains('void dispose()'));
      expect(source, contains('_cancel();'));
    });

    test(
      'ZuraffaAppRunner serializes retries and reports a failing dispose',
      () {
        final source = emit('ZuraffaAppRunner');
        expect(
          source,
          contains('if (_retrying) {'),
          reason: 'overlapping retries must not interleave two bootstraps',
        );
        expect(source, contains('_retrying = true;'));
        expect(source, contains('_retrying = false;'));
        expect(source, contains('.catchError('));
        expect(
          source,
          contains('FlutterError.reportError('),
          reason: 'a failing bootstrap disposal is reported, never unhandled',
        );
      },
    );

    test('reactive rebuilds are deferred out of the build phase', () {
      for (final name in <String>['ZfaSignalBuilder', 'ControlledWidget']) {
        final source = emit(name);
        expect(
          source,
          contains('package:flutter/scheduler.dart'),
          reason: '$name names the scheduler phase',
        );
        expect(
          source,
          contains('SchedulerPhase.persistentCallbacks'),
          reason: '$name must detect a write during the build phase',
        );
        expect(
          source,
          contains('WidgetsBinding.instance.addPostFrameCallback'),
          reason: '$name defers the rebuild instead of calling setState',
        );
      }
    });

    test('ControlledWidget marks an owned controller created on rebind', () {
      final source = emit('ControlledWidget');
      expect(
        source,
        contains('if (widget.create != null) {\n      _created = true;\n    }'),
        reason:
            'switching .value -> .create must not recreate the controller on '
            'the next didChangeDependencies',
      );
    });

    test('FlutterUncaughtErrorBridge uses a shared handler chain and restores the original when idle', () {
      final source = emit('FlutterUncaughtErrorBridge');
      // The old per-bridge save/restore pattern is gone: a non-LIFO unmount
      // must unregiser immediately rather than skip or clobber a handler.
      expect(source, isNot(contains('_installedFlutterOnError')));
      expect(source, isNot(contains('_previousFlutterOnError')));
      expect(source, isNot(contains('_installedPlatformOnError')));
      // The shared chain registers/unregisters states and dispatches through
      // only the live ones, restoring the captured original when idle.
      expect(source, contains('_FlutterUncaughtErrorBridgeChain'));
      expect(source, contains('_register(this)'));
      expect(source, contains('_unregister(this)'));
      expect(source, contains('_dispatchFlutter'));
      expect(source, contains('_dispatchPlatform'));
      expect(source, contains('_restoreIfIdle'));
      expect(
        source,
        contains('removeWhere((candidate) => identical(candidate, s))'),
        reason:
            'a bridge disposed out of order must unregiser itself from the '
            'chain immediately (not skip via an identical guard)',
      );
    });

    test('CleanView builds its slots inside the scoped context', () {
      final source = emit('CleanView');
      expect(
        source,
        contains('child: Builder('),
        reason:
            'the slot builders must receive a context below the _ZfaContextScope '
            'so CleanView.of(context) resolves the scoped context',
      );
    });
  });
}
