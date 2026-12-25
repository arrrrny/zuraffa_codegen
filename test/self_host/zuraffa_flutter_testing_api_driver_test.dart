import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The public driver surface: the store descriptor, the UI plane and the one
/// E2E API both backends implement.
void main() {
  final api = emitTesting()['lib/src/testing/zfa_e2e_driver.dart']!;

  group('ZfaE2eStore', () {
    test('is the name plus the wire codec', () {
      expect(api, contains('final class ZfaE2eStore<T>'));
      expect(
        api,
        contains('final Map<String, Object?> Function(T value) encode;'),
      );
      expect(
        api,
        contains('final T Function(Map<String, Object?> wire) decode;'),
      );
    });

    test('builds from a generated entity descriptor with strict decode', () {
      expect(
        api,
        contains(
          'static ZfaE2eStore<E> fromDescriptor<E extends ZorphyEntityBase<Object?>>(',
        ),
      );
      expect(
        api,
        contains('descriptor.fromWire(wire, mode: ZorphyWireMode.strict)'),
      );
      expect(
        api,
        contains(
          'BoundaryErr<E>(:final violations) => throw ZfaE2eProtocolError(',
        ),
      );
    });
  });

  group('ZfaE2eUi', () {
    test('declares every UI operation', () {
      expect(api, contains('abstract interface class ZfaE2eUi'));
      for (final member in <String>[
        'Future<ZfaE2eNode> tree()',
        'Future<ZfaE2eTreeDiff> diff({ZfaE2eNode? before})',
        'Future<ZfaE2eNode> waitFor(',
        'Future<String?> readText(String contractId)',
        'Future<void> tap(String contractId)',
        'Future<void> enterText(String contractId, String text)',
        'Future<void> toggle(String contractId)',
        'Future<void> select(String contractId, String option)',
        'Future<void> scrollTo(String contractId)',
        'Future<void> waitIdle()',
      ]) {
        expect(
          api,
          contains(member),
          reason: 'the UI plane is missing $member',
        );
      }
    });

    test('enterText keeps contractId and text as required positionals', () {
      // Mutation survivor (issue #1485): builtin.list.clear_0 empties the
      // `required:` list of the enterText descriptor in _uiInterface at
      // lib/src/self_host/zuraffa_flutter_testing_api_driver.dart:56. The
      // member assertions above also match the implementation's copy of the
      // signature, so the interface silently losing both positionals survived.
      // Scope this pin to the ZfaE2eUi interface declaration itself.
      final result = parseString(content: api, throwIfDiagnostics: false);
      expect(result.errors, isEmpty);
      final ui = result.unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere((c) => c.namePart.typeName.lexeme == 'ZfaE2eUi');
      final enterText = ui.body.members
          .whereType<MethodDeclaration>()
          .singleWhere((m) => m.name.lexeme == 'enterText');
      final parameters =
          enterText.parameters?.parameters ?? const <FormalParameter>[];
      expect(parameters.map((p) => p.name?.lexeme).toList(), <String>[
        'contractId',
        'text',
      ], reason: 'the interface enterText lost a required positional');
      expect(parameters.map((p) => p.type?.toSource()).toList(), <String>[
        'String',
        'String',
      ]);
      expect(
        parameters.where((p) => !p.isRequiredPositional),
        isEmpty,
        reason: 'both enterText parameters must be required positionals',
      );
    });
  });

  group('ZfaE2eDriver', () {
    test('declares the state plane', () {
      expect(api, contains('abstract interface class ZfaE2eDriver'));
      expect(api, contains('ZfaE2eUi get ui;'));
      expect(api, contains('Future<Map<String, Object?>> describe();'));
      expect(api, contains('Future<int> seedStore<T>('));
      expect(api, contains('Future<List<T>> queryStore<T>('));
      expect(api, contains('Future<Map<String, Object?>> dispatch('));
      expect(api, contains('Future<void> navigate('));
      expect(api, contains('Future<void> waitForTaskIdle({'));
      expect(api, contains('Future<void> close();'));
    });
  });
}
