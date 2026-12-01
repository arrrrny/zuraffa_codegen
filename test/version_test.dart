import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/version.dart';

void main() {
  test('packageVersion is the prerelease line', () {
    expect(packageVersion, startsWith('8.0.0-dev.'));
  });

  test('zfaToolVersion matches the package version', () {
    expect(zfaToolVersion, packageVersion);
  });
}
