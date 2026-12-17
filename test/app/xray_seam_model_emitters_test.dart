import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory model emitters', () {
    test('emit the seam state and the binding values', () {
      final seam = xraySeam();

      expect(seam, contains('final class _ZfaXrayState'));
      expect(seam, contains('final class ZfaXrayIntentBinding'));
      expect(seam, contains('final class ZfaXrayStreamBinding'));
    });
  });
}
