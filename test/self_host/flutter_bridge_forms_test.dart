import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The sync-status, form-field, menu-bar and shortcut bridges, asserted
/// through the library `flutter_bridge_forms.dart` is a part of: a part is not
/// importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('form bridges', () {
    test('the sync status model and builder carry the queue state', () {
      final source = emit('ZfaSyncStatusBuilder');
      expect(source, contains('final class ZfaSyncStatus {'));
      expect(source, contains('final class ZfaSyncStatusBuilder<'));
      expect(source, contains('final class _ZfaSyncStatusBuilderState<'));
    });

    /// Issue #1307: refresh ownership is generation-scoped, so a replacement
    /// outbox is queried immediately and an older read's `finally` cannot
    /// clear flags the newer generation owns. Issue #1159: an overlapping
    /// refresh must not stack, and a burst of enqueues must collapse into at
    /// most one queued re-run.
    test('the sync status refresh is generation-owned and coalesces', () {
      final source = emit('ZfaSyncStatusBuilder');
      expect(source, contains('int? _refreshingGeneration;'));
      expect(source, contains('int? _queuedGeneration;'));
      expect(source, contains('if (_refreshingGeneration == generation) {'));
      expect(source, contains('_queuedGeneration = generation;'));
      expect(
        RegExp(r'if \(_refreshingGeneration == generation\) \{')
            .allMatches(source)
            .length,
        greaterThanOrEqualTo(2),
        reason: 'both the entry check and the finally guard are owner-scoped',
      );
      expect(source, contains('unawaited(_refresh());'));
    });

    /// arrrrny/zuraffa_flutter#77: a refresh that resolves after a rebind (a
    /// new outbox/worker or a new interval) must not write its stale slice
    /// over the newer widget's state.
    test('the sync status refresh drops a stale generation', () {
      final source = emit('ZfaSyncStatusBuilder');
      expect(source, contains('int _generation = 0;'));
      expect(source, contains('final generation = _generation;'));
      expect(source, contains('if (!mounted || generation != _generation) {'));
      // The generation moves on both a rebind and an unmount.
      expect(
        RegExp(r'_generation\+\+;').allMatches(source).length,
        greaterThanOrEqualTo(2),
      );
    });

    /// arrrrny/zuraffa_flutter#77: `Timer.periodic` accepts a zero or negative
    /// duration, so the widget rejects one up front. Issue #2103: the check is
    /// a runtime `ArgumentError`, not a debug `assert` — stripped in release
    /// builds, where a zero-duration `Timer.periodic` would spin.
    test(
      'the sync status rejects a non-positive interval with ArgumentError',
      () {
        final source = emit('ZfaSyncStatusBuilder');
        expect(source, contains('if (widget.interval <= Duration.zero)'));
        expect(source, contains('ArgumentError.value('));
        expect(source, contains("'must be greater than zero'"));
        expect(
          source,
          isNot(contains('assert(widget.interval > Duration.zero')),
          reason:
              'the debug-only assert must be gone — it is stripped in release',
        );
      },
    );

    test('the form field resolves its violation through the scope', () {
      final source = emit('ZfaFormField');
      expect(
        source,
        contains('final class ZfaViolationScope extends InheritedWidget'),
      );
      expect(
        source,
        contains('final class ZfaFormField extends StatelessWidget'),
      );
      expect(source, contains('FieldViolation'));
    });

    test('an initializing formal carries no redundant type annotation', () {
      final menu = emit('ZfaPlatformMenuBar');
      expect(menu, isNot(contains('List<ZfaMenuEntry> this.items')));
      expect(menu, contains('this.items = const <ZfaMenuEntry>[]'));
      final sync = emit('ZfaSyncStatusBuilder');
      expect(sync, isNot(contains('Duration this.interval')));
      expect(sync, contains('this.interval = const Duration(seconds: 1)'));
    });

    test('the menu bar and shortcuts emit their platform widgets', () {
      final menu = emit('ZfaPlatformMenuBar');
      expect(menu, contains('final class ZfaMenuEntry {'));
      expect(
        menu,
        contains('final class ZfaPlatformMenuBar extends StatelessWidget'),
      );
      final shortcuts = emit('ZfaIntentShortcuts');
      expect(shortcuts, contains('final class ZfaIntentShortcuts<'));
    });
  });
}
