/// The `ZfaRoutePattern` group of the emitted navigation test suite (issue #769), split out of
/// `flutter_navigation_test_core.dart`.
library;

/// The `ZfaRoutePattern` group of the emitted navigation test suite.
const String navigationTestPatternBody = '''
group('ZfaRoutePattern', () {
  test('matches exact segments and captures parameters', () {
    final pattern = ZfaRoutePattern('/products/:id');
    expect(pattern.match('/products/42'), <String, String>{'id': '42'});
    expect(pattern.match('/products/42/reviews'), isNull);
    expect(pattern.match('/products'), isNull);
    expect(pattern.match('/other/42'), isNull);
  });

  test('expands a pattern from parameters', () {
    expect(
      ZfaRoutePattern('/products/:id').expand(<String, String>{'id': '42'}),
      '/products/42',
    );
    expect(ZfaRoutePattern('/').expand(const <String, String>{}), '/');
    expect(
      ZfaRoutePattern('/products/:id').expand(const <String, String>{}),
      isNull,
    );
  });

  test('selects only the parameters its pattern declares', () {
    expect(
      ZfaRoutePattern('/org/:id').select(<String, String>{
        'id': '42',
        'userId': '7',
      }),
      <String, String>{'id': '42'},
    );
    expect(
      ZfaRoutePattern('/org/:id').select(const <String, String>{}),
      isEmpty,
    );
  });

  test('folds a custom-scheme authority into the path', () {
    final pattern = ZfaRoutePattern('/product/:id');
    expect(pattern.match('zikzak://product/42'), <String, String>{'id': '42'});
    expect(pattern.match('/product/42'), <String, String>{'id': '42'});
    expect(pattern.match('zikzak://other/42'), isNull);
    expect(pattern.match('https://example.com/product/42'), <String, String>{
      'id': '42',
    });
  });

  test('a malformed location matches nothing instead of throwing', () {
    expect(ZfaRoutePattern('/products/:id').match('http://[::1'), isNull);
  });
});

''';
