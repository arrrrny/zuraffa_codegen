import 'package:test/test.dart';

import 'xray_seam_source.dart';

/// The X-Ray UI probe emitter (zuraffa_codegen#868 and the module-size split,
/// part of `xray_seam_factory.dart`).
///
/// The UI probes are the seam's bridge into the attached `zuraffa_ui`
/// tree/diff hook: the MCP client evaluates them by name, so each one keeps its
/// exact signature, its guard and its structured failure codes.
void main() {
  group('XrayUiProbeEmitter', () {
    test('emits the UI action and query probes with their signatures', () {
      final source = seam();

      expect(
        source,
        contains('Future<String> zfaXrayUiActJson(String requestJson)'),
      );
      expect(source, contains('String zfaXrayUiQueryJson(String requestJson)'));
      expect(source, contains('final hook = state.ui;'));
      expect(source, contains('await hook.act(request)'));
      expect(source, contains('hook.query(request)'));
    });

    test('the UI action probe accepts exactly the documented actions', () {
      final source = seam();

      for (final action in const <String>[
        'tap',
        'longPress',
        'enterText',
        'toggle',
        'select',
        'slide',
        'scrollIntoView',
        'waitFor',
        'waitIdle',
      ]) {
        expect(source, contains("'$action'"), reason: '$action is allowed');
      }
      expect(source, contains("final target = action == 'waitIdle'"));
      expect(source, contains("'target': ?target,"));
      expect(source, contains("'xray.ui.action'"));
      expect(source, contains("'xray.ui.query'"));
      expect(source, contains("'xray.ui.unavailable'"));
    });

    test('emits the store seeding probe over the registered descriptor', () {
      final source = seam();

      expect(
        source,
        contains('String zfaXraySeedStoreJson(String requestJson)'),
      );
      expect(source, contains('state.store.registry.find(storeName)'));
      // Concrete-aware seeding: the generated seam calls the runtime's
      // seedFromWire (which resolves the registered CONCRETE descriptor and
      // upserts with it) instead of decoding through the base-typed descriptor
      // and upserting base-typed values — that collapsed
      // '(Product) => String' to '(ZorphyEntityBase<Object?>) => Object?'
      // (zuraffa_core#558 / zuraffa_codegen#1867).
      expect(source, contains('final wireRecords = <Map<String, Object?>>[]'));
      expect(
        source,
        contains('state.store.seedFromWire(storeName, wireRecords)'),
      );
      expect(
        source,
        isNot(contains('state.store.upsert(descriptor, entity);')),
      );
      expect(source, isNot(contains('final ZorphyEntityBase<Object?> entity')));
      expect(source, contains("'xray.store.unknown'"));
      expect(source, contains("'xray.store.seed'"));
    });

    test('emits the task-idle probe over the bound durable runner', () {
      final source = seam();

      expect(
        source,
        contains('Future<String> zfaXrayWaitTaskIdleJson(String requestJson)'),
      );
      expect(source, contains('runner.storage.listIncompleteTasks()'));
      expect(source, contains("'xray.task.unavailable'"));
      expect(source, contains("'xray.task.timeout'"));
      expect(source, contains("'xray.request.field'"));
    });
  });
}
