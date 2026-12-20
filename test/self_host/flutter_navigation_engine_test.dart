import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_engine.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The Navigator 2.0 value types emitted into zuraffa_flutter (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:zuraffa/zuraffa.dart'),
    ], flutterNavigationEngineBody()),
  );

  group('flutterNavigationEngineBody', () {
    test('emits every engine value type', () {
      final source = emit();
      for (final type in [
        'ZfaRoutePattern',
        'ZfaDestination',
        'ZfaTabDestination',
        'ZfaDeepLinkBuffer',
        'ZfaRouteInformationParser',
        'ZfaPage',
      ]) {
        expect(source, contains('final class $type'), reason: type);
      }
      expect(source, contains('ZfaRouteState? _stateFor(String location)'));
    });

    test('the pattern expands parameters and the buffer parks deep links', () {
      final source = emit();
      expect(source, contains('String? expand('));
      expect(source, contains('String park('));
      expect(source, contains('ZfaRouteState? take('));
    });

    test('a custom-scheme authority folds into the route path', () {
      final source = emit();
      expect(source, contains('String _uriPath(Uri uri)'));
      expect(source, contains('List<String> _uriSegments(Uri uri)'));
      expect(source, contains("uri.scheme == 'http'"));
      expect(source, contains("uri.scheme == 'https'"));
      expect(source, contains('final uri = Uri.tryParse(location);'));
      expect(source, contains('final actual = _uriSegments(uri);'));
      expect(source, isNot(contains('_uriSegments(Uri.parse(location))')));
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

    test('the parser round-trips the kernel route state', () {
      final source = emit();
      expect(source, contains('parseRouteInformation('));
      expect(source, contains('restoreRouteInformation('));
    });

    test('parses clean', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
