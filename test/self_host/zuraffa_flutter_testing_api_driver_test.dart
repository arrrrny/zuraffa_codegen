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

    test('toggle keeps its required contractId positional in the interface', () {
      // Mutation survivor (issue #1486): builtin.list.clear_0 empties the
      // `required:` list of the toggle descriptor at
      // lib/src/self_host/zuraffa_flutter_testing_api_driver.dart:65. The
      // emitted ZfaE2eUi interface then declares `Future<void> toggle();`, the
      // substring check above still matches the ZfaE2eExtensionUi
      // implementation's `toggle(String contractId) {`, and no compile gate
      // catches the unbalanced override. Pin the interface member itself.
      final uiStart = api.indexOf('abstract interface class ZfaE2eUi');
      expect(uiStart >= 0, isTrue, reason: 'ZfaE2eUi is not emitted');
      final uiEnd = api.indexOf('\n}', uiStart);
      expect(uiEnd >= 0, isTrue, reason: 'ZfaE2eUi is not closed');
      final ui = api.substring(uiStart, uiEnd);
      expect(ui, contains('Future<void> toggle(String contractId);'));
      expect(
        ui,
        isNot(contains('Future<void> toggle();')),
        reason: 'toggle must not lose its required contractId parameter',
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
