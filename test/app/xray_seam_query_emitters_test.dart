import 'package:test/test.dart';

import 'xray_seam_fixture.dart';

void main() {
  group('XraySeamFactory query emitters', () {
    test('emit the query probe with its match and compare helpers', () {
      final seam = xraySeam();

      expect(seam, contains('_matches'));
      expect(seam, contains('_compareRecords'));
      expect(seam, contains('_ordered'));
    });
  });
}
