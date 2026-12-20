import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_core.dart';

/// The delegate half of the emitted navigation test suite, asserted through
/// the library `flutter_navigation_test_core_delegate.dart` is a part of.
void main() {
  group('navigationTestCoreBody delegate half', () {
    test('carries the redirect, supersession and disposal regressions', () {
      for (final marker in [
        'a redirect replaces the target location',
        'a redirect chain evaluates every destination guard',
        'a redirect cycle answers a typed failure instead of hanging',
        'a malformed initial location never throws',
        'a superseded redirect neither mutates the stack nor notifies',
      ]) {
        expect(navigationTestCoreBody, contains(marker), reason: marker);
      }
    });
  });
}
