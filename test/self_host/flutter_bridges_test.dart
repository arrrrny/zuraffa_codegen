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
      };
      expected.forEach((name, markers) {
        final source = emit(name);
        for (final marker in markers) {
          expect(source, contains(marker), reason: '$name is missing $marker');
        }
      });
    });

    test('the five bridges emit five distinct contracts', () {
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
}
