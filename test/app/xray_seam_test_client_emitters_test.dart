import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory test client emitters', () {
    test('emit the client, probe set and both transports', () {
      final client = xrayTestClient();

      expect(client, contains('final class XrayTestClient'));
      expect(client, contains('final class XrayProbeSet'));
      expect(client, contains('final class XrayVmServiceTransport'));
    });
  });
}
