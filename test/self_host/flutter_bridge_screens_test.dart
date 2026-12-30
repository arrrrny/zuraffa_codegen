import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The clean-view and app-runner bridges, asserted through the library
/// `flutter_bridge_screens.dart` is a part of: a part is not importable on its
/// own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('screen bridges', () {
    test('the clean view renders every slice slot in a scoped context', () {
      final source = emit('CleanView');
      expect(
        source,
        contains('final class CleanView<T> extends StatefulWidget'),
      );
      expect(source, contains('final class _CleanViewState<T>'));
      expect(
        source,
        contains('final class _ZfaContextScope extends InheritedWidget'),
      );
      expect(source, contains('AsyncSlice'));
    });

    test('the app runner boots, renders and disposes its container scope', () {
      final source = emit('ZuraffaAppRunner');
      expect(
        source,
        contains('final class ZuraffaAppRunner extends StatefulWidget'),
      );
      expect(source, contains('final class _ZuraffaAppRunnerState'));
      expect(
        source,
        contains('final class _ZfaContainerScope extends InheritedWidget'),
      );
      expect(source, contains('ZuraffaBootstrap'));
    });

    test('the app runner owns the X-Ray registrar lifecycle', () {
      final source = emit('ZuraffaAppRunner');
      expect(source, contains('abstract interface class ZfaXrayUiRegistrar'));
      expect(source, contains('final ZfaXrayUiRegistrar? xrayRegistrar;'));
      // Finding 2: an attach failure must not stop _run() — initState routes
      // the attach through the reporting helper and then always boots.
      expect(source, contains('_attachXray(widget.xrayRegistrar);'));
      expect(source, contains('unawaited(_run());'));
      expect(
        source,
        isNot(contains('widget.xrayRegistrar?.attach();')),
        reason: 'the unguarded direct attach must be gone',
      );
      // Finding 2 + #2101: the replacement detaches the TRACKED registrar
      // (_attachedRegistrar), clears it, then attaches the replacement —
      // never the unattached `previous` — so a failed detach cannot wedge
      // the replacement or leave the old driver attached.
      expect(
        source,
        contains(
          '_detachXray(_attachedRegistrar);\n'
          '    _attachedRegistrar = null;\n'
          '    _attachXray(next);',
        ),
        reason: 'the replacement detaches the tracked registrar, not previous',
      );
      expect(
        source,
        isNot(contains('_detachXray(previous);')),
        reason: 'the unattached previous must never be detached',
      );
      expect(source, contains('_attachXray(next);'));
      expect(
        source,
        contains(
          "context: ErrorDescription('while detaching the X-Ray UI driver'),",
        ),
        reason: 'the detach failure is reported, never swallowed',
      );
      expect(
        source,
        contains(
          "context: ErrorDescription('while attaching the X-Ray UI driver'),",
        ),
        reason: 'the attach failure is reported, never swallowed',
      );
      // Finding 2 + the related architecture note: the runner tracks the
      // registrar it actually attached, so dispose detaches THAT registrar
      // and a failed detach cannot wedge the replacement.
      expect(source, contains('ZfaXrayUiRegistrar? _attachedRegistrar;'));
      expect(source, contains('_detachXray(_attachedRegistrar);'));
      expect(source, contains('_attachedRegistrar = null;'));
      // The wedge: an unchanged registrar that is NOT attached re-attaches
      // instead of early-returning and leaving the attachment missing.
      expect(
        source,
        contains(
          'if (identical(previous, next) && '
          'identical(_attachedRegistrar, next)) {\n'
          '      return;\n'
          '    }',
        ),
        reason: 'the early return requires the registrar to be attached',
      );
      expect(
        source,
        contains('re-attach to recover'),
        reason: 'an unattached-but-same registrar must re-attach',
      );
      expect(source, contains('_attachXray(next);'));
    });

    test('the X-Ray lifecycle is isolated per call and never propagates', () {
      final source = emit('ZuraffaAppRunner');
      // Each lifecycle failure is caught and reported independently.
      expect(source, contains('} on Object catch (error, stack) {'));
      expect(source, contains('FlutterError.reportError('));
      // The attach helper treats a throwing attach as not-attached so the
      // runner can recover on a later rebuild.
      expect(
        source,
        contains('_attachedRegistrar = null;'),
        reason: 'a throwing attach must not leave a stale attachment',
      );
      // #2101: when the lifecycle seam disables the X-Ray calls, the rebuild
      // detaches the tracked registrar and clears it before returning, so a
      // disabled (release-path) rebuild cannot leave a driver attached that
      // the next active rebuild would not detach again.
      expect(
        source,
        contains(
          'if (!_xrayActive()) {\n'
          '      _detachXray(_attachedRegistrar);\n'
          '      _attachedRegistrar = null;\n'
          '      return;\n'
          '    }',
        ),
        reason: 'a disabled seam detaches the tracked registrar before returning',
      );
    });

    test('the release seam lets a test drive the release path in debug', () {
      final source = emit('ZuraffaAppRunner');
      // Finding 9: the seam is a nullable predicate defaulting to the release
      // build default, so a debug test can select the release path (no
      // attach/detach) without a release build.
      expect(source, contains('bool Function()? xrayLifecycleEnabled'));
      expect(
        source,
        contains(
          'return widget.xrayLifecycleEnabled?.call() ?? !kReleaseMode;',
        ),
        reason: 'the default must remain the kReleaseMode guard',
      );
      // The lifecycle calls are all behind the seam.
      expect(source, contains('if (_xrayActive())'));
      expect(
        source,
        isNot(contains('assert(() {\n      widget.xrayRegistrar')),
      );
      expect(
        source,
        contains('package:flutter/foundation.dart'),
        reason: 'the default guard reads the const kReleaseMode',
      );
    });

    // #2101: a bootstrap that resolves after the widget was superseded or
    // unmounted must be disposed through _disposeBootstrap, so a throwing
    // dispose is reported instead of escaping as an unhandled async error.
    test(
      'the app runner routes a stale bootstrap disposal through _disposeBootstrap',
      () {
        final source = emit('ZuraffaAppRunner');
        expect(source, contains('final stale = result.valueOrNull;'));
        expect(source, contains('await _disposeBootstrap(stale);'));
        expect(
          source,
          isNot(contains('await result.valueOrNull?.dispose();')),
          reason: 'the unguarded stale dispose must be gone',
        );
      },
    );

    // Issue #1464 mutation survivor: builtin.function.arg4_1 swaps the
    // indentation of the two closing-paren lines after the ErrorDescription
    // string in the `_disposeBootstrap` template. The formatter normalizes
    // that whitespace, so the emitted golden passes straight through the
    // rewrite; pin the raw pre-format body so the shuffle cannot pass silently.
    test(
      'the app runner dispose template pins its ErrorDescription closers',
      () {
        final library = flutterBridgeLibrary(
          WidgetBridgeDescriptor(widgetClass: 'ZuraffaAppRunner'),
        );
        final state = library.body.whereType<Class>().singleWhere(
          (c) => c.name == '_ZuraffaAppRunnerState',
        );
        final disposeBootstrap = state.methods.singleWhere(
          (m) => m.name == '_disposeBootstrap',
        );
        final raw = disposeBootstrap.body.toString();
        expect(
          raw,
          contains(
            '      context: ErrorDescription(\n'
            "        'while disposing the ZuraffaAppRunner bootstrap',\n"
            '      ),\n'
            '    ),\n'
            '  );',
          ),
        );
        expect(
          raw,
          isNot(
            contains(
              '      context: ErrorDescription(\n'
              "        'while disposing the ZuraffaAppRunner bootstrap',\n"
              '    ),\n'
              '      ),\n'
              '  );',
            ),
          ),
          reason: 'builtin.function.arg4_1 swaps the two closer lines',
        );
      },
    );
  });
}
