import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The X-Ray probe emitter (zuraffa_codegen#868, split out of
/// `xray_seam_factory.dart`).
///
/// A probe is the seam's public contract: the MCP bridge evaluates it by
/// name, so each documented probe must keep its exact signature and answer.
void main() {
  const factory = XraySeamFactory();

  String seam() => factory
      .emit(appName: 'demo_app', coreVersion: '8.0.0-dev.38')
      .firstWhere((operation) => operation.path == XraySeamFactory.seamPath)
      .content!;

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

    test('the dispatch probe decodes through the registered binding', () {
      final source = seam();

      expect(source, contains('final binding = state.intents[name];'));
      expect(source, contains('binding.dispatch(intent)'));
    });
  });
}
