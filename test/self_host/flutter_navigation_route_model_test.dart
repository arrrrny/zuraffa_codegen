/// Pairs with `lib/src/self_host/flutter_navigation_route_model.dart`.
library;

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_engine.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The route-pattern and destination value types of the navigation engine
/// (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationEngineBody()),
  );

  group('the route-model part', () {
    test('emits the route pattern and destination value types', () {
      final source = emit();
      for (final type in [
        'ZfaRoutePattern',
        'ZfaDestination',
        'ZfaTabDestination',
      ]) {
        expect(source, contains('final class $type'), reason: type);
      }
    });
  });
}
