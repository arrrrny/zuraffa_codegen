import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_support.dart';

/// The code_builder helpers the navigation engine is written with (issue #769).
void main() {
  String emitAll(List<Spec> specs) => CodeBuilderFactory.emit(
    navLibrary([Directive.import('dart:async')], specs),
  );

  String emit(Spec spec) => emitAll([spec]);

  group('navigation support', () {
    test('navLibrary assembles directives and body', () {
      final source = emit(navField('count', refer('int')));
      expect(source, contains("import 'dart:async';"));
      expect(source, contains('final int count;'));
      expect(
        parseString(content: source, throwIfDiagnostics: false).errors,
        isEmpty,
      );
    });

    test('navType renders generics and navNullable marks any reference', () {
      expect(
        emit(
          navField(
            'pending',
            navNullable(navType('Future', [navType('void')])),
          ),
        ),
        contains('final Future<void>? pending;'),
      );
      expect(
        emit(
          navField(
            'guard',
            navNullable(navFunction(refer('bool'), [refer('String')])),
          ),
        ),
        contains('final bool Function(String)? guard;'),
      );
    });

    test('navParam and navNamed render positional and named parameters', () {
      final source = emit(
        navMethod(
          'route',
          required: [navParam('location', refer('String'))],
          named: [
            navNamed('replace', refer('bool')),
            navNamed('fallback', navNullable(refer('String')), required: false),
          ],
          body: const Code('return location;'),
        ),
      );
      expect(
        source,
        contains(
          'route(String location, {required bool replace, String? fallback})',
        ),
      );
    });

    test(
      'navKey, navNamedToThis and navNamedDefault forward to super and this',
      () {
        final source = emit(
          Class(
            (b) => b
              ..name = 'Counter'
              ..fields.addAll([
                navField('label', refer('String')),
                navField('count', refer('int')),
              ])
              ..constructors.add(
                Constructor(
                  (c) => c
                    ..optionalParameters.addAll([
                      navKey(),
                      navNamedToThis('label'),
                      navNamedDefault('count', refer('int'), const Code('0')),
                    ]),
                ),
              ),
          ),
        );
        expect(
          source,
          contains(
            'Counter({super.key, required this.label, this.count = 0});',
          ),
        );
      },
    );

    test('navNamedValue keeps its type on a defaulted named parameter', () {
      final source = emit(
        navMethod(
          'reset',
          named: [navNamedValue('start', refer('int'), const Code('0'))],
          body: const Code('return start;'),
        ),
      );
      expect(source, contains('reset({int start = 0})'));
    });

    test('navGetter and navMethod carry override, async and docs', () {
      final source = emitAll([
        navGetter(
          'ready',
          refer('bool'),
          const Code('return true;'),
          override: true,
        ),
        navMethod(
          'load',
          returns: navType('Future', [refer('void')]),
          async: true,
          override: true,
          docs: ['/// Loads.'],
          body: const Code('await Future<void>.value();'),
        ),
      ]);
      expect(source, contains('bool get ready'));
      expect(source, contains('Future<void> load() async'));
      expect(source, contains('/// Loads.'));
      expect('@override'.allMatches(source), hasLength(2));
    });
  });
}
