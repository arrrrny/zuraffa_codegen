// Pairs with `lib/src/self_host/flutter_bridge_test_suites_group.dart` through
// the shared `flutter_bridges.dart` library; a part is not importable on its
// own.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The moved tail-of-switch group (`_bridgeSmokeTestGroup`) in
/// `flutter_bridge_test_suites_group.dart`: the eight bridge names dispatched
/// there, with the main suites file and the generation-scoped tail still
/// serving their own keys. Emitting these builders proves the part contributes
/// the same strings the single-switch form did and that the dispatcher still
/// routes kept and tail keys correctly (the `??` does not shadow them).
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeTestLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('issue 2665: generated lifecycle test registers temp/bootstrap teardown (defect 6)', () {
    test('the generated ZfaAppLifecycleBridge test tears down the temp dir and bootstrap', () {
      final generated = emit('ZfaAppLifecycleBridge');
      // The generated lifecycle test creates a tempDir + bootstrap and must
      // register teardown for both, so a failure still cleans them up.
      // (issue #2665 defect 6, finding 9)
      expect(
        generated,
        contains('addTearDown'),
        reason: 'the generated lifecycle test must register a teardown',
      );
      expect(
        generated,
        contains('tempDir'),
        reason: 'temp dir cleanup missing',
      );
      expect(
        generated,
        contains('bootstrap.dispose'),
        reason: 'bootstrap dispose missing',
      );
    });

    test(
      'avoids FakeAsync dart:io deadlocks in lifecycle test (zuraffa#2761)',
      () {
        final generated = emit('ZfaAppLifecycleBridge');
        expect(generated, contains('createTempSync'));
        expect(generated, contains('deleteSync'));
        expect(
          generated,
          contains('tester.runAsync(() => bootstrap.dispose())'),
        );
        expect(
          generated,
          isNot(contains('addTearDown(() => bootstrap.dispose())')),
        );
      },
    );
  });

  group('bridge test-suite group emitter', () {
    test('supplies the moved ZfaStoreQueryBuilder mount suite', () {
      expect(
        emit('ZfaStoreQueryBuilder'),
        contains(
          'ZfaStoreQueryBuilder renders loading, ready and failed slices',
        ),
      );
    });

    test('supplies the moved ZfaPlatformMenuBar mount suite', () {
      expect(
        emit('ZfaPlatformMenuBar'),
        contains('ZfaPlatformMenuBar renders its child above the menu entries'),
      );
    });

    test('still serves a kept key from the main suites file', () {
      expect(
        emit('ZfaSignalBuilder'),
        contains('ZfaSignalBuilder rebuilds when its signal changes'),
      );
    });

    test('falls through a tail-only key to the generation-scoped tail', () {
      expect(
        emit('ZfaTaskProgressBuilder'),
        contains('polls a replacement storage before the old read settles'),
      );
    });
  });

  group('issue #2643 generated-test setup gap', () {
    test('ZfaIntentShortcuts dispatch test focuses the shortcuts subtree before dispatching', () {
      final source = emit('ZfaIntentShortcuts');
      const dispatchTitle = 'ZfaIntentShortcuts dispatches the bound intent';
      const autofocusTitle = 'ZfaIntentShortcuts autofocus defaults';
      final dispatchStart = source.indexOf(dispatchTitle);
      expect(
        dispatchStart,
        isNonNegative,
        reason: 'the dispatch suite must be emitted',
      );
      final autofocusStart = source.indexOf(autofocusTitle, dispatchStart);
      final dispatchBlock = autofocusStart < 0
          ? source.substring(dispatchStart)
          : source.substring(dispatchStart, autofocusStart);

      // The bridge defaults autofocus:false, so an unfocused subtree never
      // receives the key event and the dispatch silently does not fire. The
      // generated dispatch test must focus the shortcuts subtree explicitly,
      // before the key event, instead of relying on the default.
      final focusIdx = dispatchBlock.indexOf('requestFocus');
      expect(
        focusIdx,
        isNonNegative,
        reason:
            'the dispatch test must focus the CallbackShortcuts subtree: '
            'the bridge defaults autofocus:false, so an unfocused subtree '
            'never receives the key event and the dispatch silently does not fire',
      );
      final keyIdx = dispatchBlock.indexOf(
        'sendKeyEvent(LogicalKeyboardKey.enter)',
      );
      expect(
        keyIdx,
        isNonNegative,
        reason: 'the dispatch must still send the enter key',
      );
      expect(
        focusIdx,
        lessThan(keyIdx),
        reason: 'the subtree focus must precede the key event',
      );

      // The fix focuses the test; it must not flip the bridge default.
      expect(
        source,
        contains('autofocus must default to false'),
        reason: 'the autofocus-default-false suite must still be emitted',
      );
    });
  });
}
