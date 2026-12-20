import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_port_support.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The resolver/bookkeeping half of the emitted router delegate's navigation
/// port (issue #769).
void main() {
  String emit() => CodeBuilderFactory.emit(
    navLibrary(
      [
        Directive.import('dart:async'),
        Directive.import('package:flutter/widgets.dart'),
        Directive.import('package:zuraffa/zuraffa.dart'),
      ],
      [
        Class(
          (b) => b
            ..name = 'ZfaRouterDelegate'
            ..implements.add(refer('ZfaNavigationPort'))
            ..methods.addAll(navigationPortSupportMethods()),
        ),
      ],
    ),
  );

  group('navigationPortSupportMethods', () {
    test('emits the resolution and bookkeeping helpers', () {
      final source = emit();
      for (final member in [
        '_disposedFailure',
        '_lookup',
        '_shellOf',
        '_destinationFor',
        '_activeTabNavigator',
        '_resolve',
        '_redirect',
        '_match',
        '_withMatch',
        '_commit',
        '_selectTab',
        '_notify',
      ]) {
        expect(source, contains(member), reason: member);
      }
    });

    test('parses clean in a delegate-shaped class', () {
      expect(
        parseString(content: emit(), throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });
  });
}
