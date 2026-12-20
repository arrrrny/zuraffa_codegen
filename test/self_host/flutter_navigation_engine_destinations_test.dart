import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_engine.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The route-pattern and destination value types emitted into
/// zuraffa_flutter, asserted through the library
/// `flutter_navigation_engine_destinations.dart` is a part of.
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationEngineBody()),
  );

  group('navigation engine destinations', () {
    test('the pattern and destination classes are emitted', () {
      final source = emit();
      expect(source, contains('final class ZfaRoutePattern'));
      expect(source, contains('final class ZfaDestination'));
      expect(source, contains('String? expand('));
    });

    test('a missing path parameter expands to null, never to ":name"', () {
      final source = emit();
      expect(
        source,
        contains('final value = parameters[segment.substring(1)];'),
      );
      expect(source, contains('if (value == null) {'));
      expect(source, contains('return null;'));
      expect(source, isNot(contains('?? segment')));
    });
  });
}
