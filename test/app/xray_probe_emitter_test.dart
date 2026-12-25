import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray probe emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// A probe is the seam's public contract: the MCP bridge evaluates it by
/// name, so each documented probe must keep its exact signature and answer.
void main() {
  const factory = XraySeamFactory();

  String seam() {
    final operations = factory.emit(
      appName: 'demo_app',
      coreVersion: '8.0.0-dev.38',
    );
    return operations
        .where(
          (operation) =>
              operation.path == XraySeamFactory.seamPath ||
              operation.path.startsWith('lib/src/xray/zfa_xray/'),
        )
        .map((operation) => operation.content!)
        .join('\n');
  }

  group('XrayProbeEmitter', () {
    test('emits the four documented synchronous probes', () {
      final source = seam();

      expect(source, contains('String zfaXrayDescribeJson()'));
      for (final probe in const <String>[
        'zfaXrayQueryStoreJson',
        'zfaXrayDispatchIntentJson',
        'zfaXrayTreeJson',
        'zfaXrayDiffJson',
      ]) {
        expect(
          source,
          contains('String $probe(String requestJson)'),
          reason: '$probe is evaluated by name',
        );
      }
    });

    test('emits the stream probes and the asynchronous navigate probe', () {
      final source = seam();

      for (final probe in const <String>[
        'zfaXrayOpenStreamJson',
        'zfaXrayPollStreamJson',
        'zfaXrayCancelStreamJson',
      ]) {
        expect(source, contains('String $probe(String requestJson)'));
      }
      expect(
        source,
        contains('Future<String> zfaXrayNavigateJson(String requestJson)'),
      );
    });

    test('emits the UI action and query probes', () {
      final source = seam();

      expect(
        source,
        contains('Future<String> zfaXrayUiActJson(String requestJson)'),
      );
      expect(source, contains('String zfaXrayUiQueryJson(String requestJson)'));
      for (final action in const <String>[
        'tap',
        'longPress',
        'enterText',
        'toggle',
        'select',
        'slide',
        'scrollIntoView',
        'waitFor',
      ]) {
        expect(source, contains("'$action'"), reason: '$action is allowed');
      }
      expect(source, contains('await hook.act(request)'));
      expect(source, contains('hook.query(request)'));
    });

    test('emits the store seeding and task idle probes', () {
      final source = seam();

      expect(
        source,
        contains('String zfaXraySeedStoreJson(String requestJson)'),
      );
      expect(source, contains('.fromWire(entry, mode: ZorphyWireMode.strict)'));
      expect(source, contains('state.store.upsert(descriptor, entity);'));
      expect(
        source,
        contains('Future<String> zfaXrayWaitTaskIdleJson(String requestJson)'),
      );
      expect(source, contains('runner.storage.listIncompleteTasks()'));
      expect(source, contains("'xray.task.timeout'"));
    });

    test('the dispatch probe decodes through the registered binding', () {
      final source = seam();

      expect(source, contains('final binding = state.intents[name];'));
      expect(source, contains('binding.dispatch(intent)'));
    });
  });
}
