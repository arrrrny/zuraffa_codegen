import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// Pairing test for the split-out [ZuraffaFlutterTestingApiWireCodec]
/// extension (AGENTS.md rule 11): the wire-codec builder is wired into the
/// reassembled facade, so the public emission must carry the adapter.
void main() {
  final api = emitTestingSingle();

  test('the split-out wire codec builder is wired into the facade', () {
    expect(api, contains('class ZfaE2eWireCodec'));
    expect(api, contains('decodeNode'));
    expect(api, contains('treeDiffBetween'));
    expect(api, contains('encodeNode'));
  });

  test('the codec keeps the strict generated codecs around the legacy shape', () {
    expect(api, contains('ZorphyWireMode.strict'));
    expect(api, contains('resolvedText'));
  });
}
