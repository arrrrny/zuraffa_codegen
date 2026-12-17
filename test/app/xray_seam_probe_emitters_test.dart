import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory probe emitters', () {
    test('emit the navigate probe and its extension', () {
      final seam = xraySeam();

      expect(seam, contains('ext.zuraffa.navigate'));
      expect(seam, contains('zfaXrayNavigateJson'));
    });
  });
}
