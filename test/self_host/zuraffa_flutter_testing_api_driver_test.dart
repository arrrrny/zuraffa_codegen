import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The public driver surface: the store descriptor, the UI plane and the one
/// E2E API both backends implement.
void main() {
  final api = emitTestingSingle(); // reassembled single facade (lossless from the #1865 split)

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
      // Mutation survivor (issue #1490): builtin.list.clear_0 on the `docs:`
      // list of the `describe` method at
      // lib/src/self_host/zuraffa_flutter_testing_api_driver.dart:110.
      // Emptying the list drops the emitted doc comment while the signature
      // assertion above still passes. Pin the doc block and its adjacency to
      // the signature so the change cannot pass silently.
      expect(
        api,
        contains('''
  /// What the app exposes right now: route, store types, intents,
  /// streams, whether a UI hook is attached, and any pending tasks
  /// it reports.
  Future<Map<String, Object?>> describe();'''),
      );
      expect(api, contains('Future<List<T>> queryStore<T>('));
      expect(api, contains('Future<Map<String, Object?>> dispatch('));
      expect(api, contains('Future<void> navigate('));
      expect(api, contains('Future<void> waitForTaskIdle({'));
      expect(api, contains('Future<void> close();'));
    });

    test(
      'declares taskName and timeout as named parameters of waitForTaskIdle',
      () {
        // Mutation survivor (issue #1497): builtin.list.clear_0 empties the
        // `optional:` list of the waitForTaskIdle descriptor at
        // lib/src/self_host/zuraffa_flutter_testing_api_driver.dart:193, so the
        // emitted ZfaE2eDriver interface drops both named parameters while the
        // channel driver later in the same file keeps them — the loose
        // `Future<void> waitForTaskIdle({` assertion above still matched that
        // other site. Pin the interface's own emitted signature so the change
        // cannot pass silently.
        final driver = api.substring(
          0,
          api.indexOf('abstract base class ZfaE2eChannelDriver'),
        );
        final signature = RegExp(r'Future<void> waitForTaskIdle\(([\s\S]*?)\);')
            .firstMatch(driver);
        expect(
          signature,
          isNotNull,
          reason: 'the emitted ZfaE2eDriver waitForTaskIdle method',
        );
        final params = signature!.group(1)!;
        expect(params, contains('String? taskName'));
        expect(params, contains('Duration timeout'));
        expect(params, contains('const Duration(seconds: 30)'));
      },
    );

    test('declares navigate path and query parameters as optional named', () {
      // The emitted interface is the contract every backend implements:
      // emptying the `optional:` list drops both named parameters from
      // `ZfaE2eDriver.navigate`, and the `contains('Future<void> navigate(')`
      // check above would not notice. Pin the concrete interface block —
      // sliced to the interface declaration so the channel override's copy
      // can never satisfy it. (Mutation survivor: builtin.list.clear_0 on
      // the `optional:` list of the `navigate` method, issue #1496.)
      final driver = api.substring(
        api.indexOf('abstract interface class ZfaE2eDriver'),
        api.indexOf('abstract base class ZfaE2eChannelDriver'),
      );
      expect(
        driver,
        contains('''
  Future<void> navigate(
    String route, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
  });'''),
      );
    });
  });
}
