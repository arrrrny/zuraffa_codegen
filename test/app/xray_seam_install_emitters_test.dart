import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory install emitters', () {
    test('emit install, uninstall and the extension registration', () {
      final seam = xraySeam();

      expect(seam, contains('zfaXrayInstall'));
      expect(seam, contains('zfaXrayUninstall'));
      expect(seam, contains('registerExtension'));
    });
  });
}
