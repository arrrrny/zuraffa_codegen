import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_bridges.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// The market, connectivity and feature-flag bridges (issue #789), asserted
/// through the library `flutter_bridge_runtime.dart` is a part of: a part is
/// not importable on its own.
void main() {
  String emit(String widgetClass) => CodeBuilderFactory.emit(
    flutterBridgeLibrary(WidgetBridgeDescriptor(widgetClass: widgetClass)),
  );

  group('runtime bridges', () {
    test('the market scope threads the active market through the subtree', () {
      final source = emit('ZfaMarketScope');
      expect(source, contains('class ZfaMarketScope extends InheritedWidget'));
      expect(
        source,
        contains('static ZfaMarketContext of(BuildContext context)'),
      );
      expect(
        source,
        contains('static ZfaMarketContext? maybeOf(BuildContext context)'),
      );
      expect(source, contains('return oldWidget.market != market;'));
    });

    test('the connectivity banner rebuilds on the service state', () {
      final source = emit('ZfaConnectivityBanner');
      expect(source, contains('ZfaConnectivityService'));
      expect(source, contains('class _ZfaConnectivityBannerState'));
      expect(source, contains('didUpdateWidget'));
      expect(source, contains('dispose'));
    });

    // Issue #2102: both bridges must defer a setState that lands while the tree
    // is building, like ZfaSignalBuilder and ControlledWidget do.
    test('the connectivity banner defers setState out of the build phase (issue #2102)', () {
      final source = emit('ZfaConnectivityBanner');
      expect(source, contains('SchedulerPhase.persistentCallbacks'));
      expect(source, contains('addPostFrameCallback'));
      expect(source, contains('_rebuild();'));
    });

    test('the feature-flag builder assigns the value before deferring (issue #2102)', () {
      final source = emit('ZfaFeatureFlagBuilder');
      expect(source, contains('SchedulerPhase.persistentCallbacks'));
      expect(source, contains('addPostFrameCallback'));
      expect(source, contains('_rebuild();'));
      // The value must be assigned BEFORE the deferred rebuild so the
      // post-frame build renders the latest flag, not a stale one.
      expect(
        source.indexOf('_value = next;'),
        greaterThanOrEqualTo(0),
        reason: 'the bridge must keep the latest value in its field',
      );
      expect(
        source.indexOf('_value = next;'),
        lessThan(source.indexOf('_rebuild();')),
        reason: '_value = next must precede the deferred _rebuild() call',
      );
    });

    /// Issue #1159: the banner's copy is the app's to localize; the English
    /// defaults are fallbacks, never the only option.
    test('the connectivity banner lets the app localize its copy', () {
      final source = emit('ZfaConnectivityBanner');
      expect(source, contains('final String? offlineMessage;'));
      expect(source, contains('final String? signInPausedMessage;'));
      expect(
        source,
        contains("widget.signInPausedMessage ?? 'Waiting for network sign-in'"),
      );
      expect(source, contains("widget.offlineMessage ?? 'Offline'"));
    });

    test('the feature-flag builder watches one typed flag', () {
      final source = emit('ZfaFeatureFlagBuilder');
      expect(source, contains('FeatureFlagService'));
      expect(source, contains('class _ZfaFeatureFlagBuilderState'));
      expect(source, contains('didUpdateWidget'));
      expect(source, contains('dispose'));
    });

    test('the nullable value field is not initialized to null', () {
      final source = emit('ZfaFeatureFlagBuilder');
      expect(source, isNot(contains('_value = null')));
      expect(source, contains('Object? _value;'));
    });

    test('every runtime bridge emits a parseable library', () {
      for (final name in ManifestReader.kBridges.where(
        (name) =>
            name.startsWith('Zfa') &&
            const {
              'ZfaMarketScope',
              'ZfaConnectivityBanner',
              'ZfaFeatureFlagBuilder',
            }.contains(name),
      )) {
        final result = parseString(
          content: emit(name),
          throwIfDiagnostics: false,
        );
        expect(result.errors, isEmpty, reason: name);
      }
    });
  });

  group('issue 2540: feature flag guarded change (citation)', () {
    test('ZfaFeatureFlagBuilder._onChanged guards the rebuild with next != _value', () {
      final source = emit('ZfaFeatureFlagBuilder');
      expect(source, contains('if (next != _value) {'));
      // The guarded path assigns the value and defers the rebuild only when it
      // differs; the started path has no direct setState (defect #3).
      expect(source, contains('_value = next;'));
      expect(source, contains('_rebuild();'));
      expect(source, isNot(contains('setState(() => _value = next);')));
    });
  });
}
