/// Pairs with `lib/src/self_host/flutter_navigation_test_redirects.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation_test_redirects.dart';

void main() {
  group('navigationTestRedirectsBody', () {
    test('carries the redirect guards, hop bounds and call context', () {
      for (final marker in [
        'a redirect chain evaluates every destination guard',
        'a redirect cycle answers a typed failure instead of hanging',
        'a redirect that never settles answers a typed hop-limit failure',
        'a terminal guard exactly at the hop ceiling lands on the terminal state',
        'a redirect guard receives the navigation call context',
      ]) {
        expect(navigationTestRedirectsBody, contains(marker), reason: marker);
      }
    });

    test('simple index interpolations remain lint-clean after extraction', () {
      expect(navigationTestRedirectsBody, contains("name: 'r\$index'"));
      expect(navigationTestRedirectsBody, contains("path: '/r\$index'"));
      expect(
        navigationTestRedirectsBody,
        contains("builder: (state) => Text('/r\$index')"),
      );
      expect(navigationTestRedirectsBody, isNot(contains(r'r${index}')));
      expect(
        navigationTestRedirectsBody,
        contains(r"'/r${index + 1}'"),
        reason: 'arithmetic still requires interpolation braces',
      );
    });
  });
}
