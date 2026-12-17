import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory test suite emitters', () {
    test('emit the zfa_xray group over the fake ports', () {
      final suite = xrayTestSuite();

      expect(suite, contains("group('zfa_xray'"));
      expect(suite, contains('final class _FakeNavigation'));
      expect(suite, contains('final class _FakeUiHook'));
    });
  });
}
