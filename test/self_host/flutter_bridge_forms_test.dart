import 'dart:io';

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

    /// Issue #2104: `ZfaFieldViolationMatch.matches` carries an overly broad
    /// `normalized.endsWith('/$field')` fallback, so a violation on
    /// `/billing/email` falsely attaches to the unrelated top-level `email`
    /// (and `/email` does not match a `/email` `field`, because the leading
    /// `/` is never normalized on the field side). This test runs the EMITTED
    /// extension — extracted verbatim from the generated library — against
    /// real `FieldViolation` objects, so it fails on the unfixed emitter and
    /// passes once the fix lands. It is the bug-mode reproduction.
    test('matches does not false-attach a nested violation to a top-level field (#2104)', () async {
      final source = emit('ZfaFormField');
      const marker = 'extension ZfaFieldViolationMatch';
      final start = source.indexOf(marker);
      expect(
        start,
        greaterThanOrEqualTo(0),
        reason: 'emitted ZfaFieldViolationMatch extension not found',
      );
      // The extension is the emitter's own output; take it verbatim (it is the
      // last top-level declaration and self-contained: only FieldViolation.path).
      final extension = source.substring(start);
      expect(extension, contains('bool matches(String field)'));

      final driver = StringBuffer()
        ..writeln("import 'dart:io';")
        ..writeln("import 'package:zuraffa_core/zuraffa_core.dart';")
        ..writeln()
        ..write(extension)
        ..writeln()
        ..writeln(r'void main() {')
        ..writeln(r'  final failures = <String>[];')
        ..writeln(
          r'  void check(String label, bool cond) { if (!cond) failures.add(label); }',
        )
        ..writeln(
          r"  FieldViolation v(String path) => FieldViolation(path: path, expected: 'String', actual: 'int');",
        )
        // Brief #2104: /email matches email and /email.
        ..writeln(
          r"  check('/email matches email', v('/email').matches('email'));",
        )
        ..writeln(
          r"  check('/email matches /email', v('/email').matches('/email'));",
        )
        // /items[0]/name and /address/city match items and address.
        ..writeln(
          r"  check('/items[0]/name matches items', v('/items[0]/name').matches('items'));",
        )
        ..writeln(
          r"  check('/address/city matches address', v('/address/city').matches('address'));",
        )
        // /billing/email does NOT match email (only billing and billing/email).
        ..writeln(
          r"  check('/billing/email does not match email', !v('/billing/email').matches('email'));",
        )
        ..writeln(
          r"  check('/billing/email matches billing', v('/billing/email').matches('billing'));",
        )
        ..writeln(
          r"  check('/billing/email matches billing/email', v('/billing/email').matches('billing/email'));",
        )
        // Negative controls: a violation must not bleed the other way.
        ..writeln(
          r"  check('/email does not match billing', !v('/email').matches('billing'));",
        )
        ..writeln(
          r"  check('/name does not match user/name', !v('/user/name').matches('name'));",
        )
        ..writeln(r'  if (failures.isNotEmpty) {')
        ..writeln(r"    stderr.writeln('FAILURES:');")
        ..writeln(
          r"    for (final f in failures) { stderr.writeln('  - $f'); }",
        )
        ..writeln(r'    exit(1);')
        ..writeln(r'  }')
        ..writeln(r"  print('ALL MATCH ASSERTIONS PASSED');")
        ..writeln(r'}');

      final pkgConfig = File('.dart_tool/package_config.json').absolute.path;
      expect(
        File(pkgConfig).existsSync(),
        isTrue,
        reason: 'package_config.json not resolvable from the package root',
      );
      final driverFile = File(
        '${Directory.systemTemp.path}/issue2104_matches_driver_'
        '${DateTime.now().microsecondsSinceEpoch}.dart',
      );
      driverFile.writeAsStringSync(driver.toString());
      addTearDown(() {
        if (driverFile.existsSync()) driverFile.deleteSync();
      });

      final result = await Process.run(Platform.resolvedExecutable, [
        '--packages=$pkgConfig',
        'run',
        driverFile.path,
      ]);
      expect(
        result.exitCode,
        0,
        reason:
            'emitted matches regression failed on the unfixed emitter:\n'
            'stdout:\n${result.stdout}\nstderr:\n${result.stderr}',
      );
    });
  });

  group('issue 2540: sync status guarded refresh (citation)', () {
    test(
      'ZfaSyncStatusBuilder._refresh guards setState on (pending, conflicts)',
      () {
        final source = emit('ZfaSyncStatusBuilder');
        expect(source, contains('current is AsyncSliceReady<ZfaSyncStatus>'));
        expect(source, contains('current.data.pending == pending'));
        expect(source, contains('current.data.conflicts == conflicts'));
        // The error path still sets a failed slice (a genuine change).
        expect(source, contains('AsyncSlice.failed'));
        // And the happy path still writes a ready slice when it changes.
        expect(source, contains('isRefreshing: false'));
      },
    );
  });
}
