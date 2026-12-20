/// The parser and deep-link buffer groups of the emitted navigation test suite (issue #769), split out of
/// `flutter_navigation_test_core.dart`.
library;

/// The parser and deep-link buffer groups of the emitted navigation test suite.
const String navigationTestParserBody = '''
group('ZfaRouteInformationParser', () {
  test('round-trips a location through the kernel state', () async {
    const parser = ZfaRouteInformationParser();
    final state = await parser.parseRouteInformation(
      RouteInformation(uri: Uri.parse('/products/42?tab=2')),
    );
    expect(state.location, '/products/42?tab=2');
    expect(state.matchedLocation, '/products/42');
    expect(state.queryParameters['tab'], '2');
    expect(
      parser.restoreRouteInformation(state).uri.toString(),
      '/products/42?tab=2',
    );
  });
});

group('ZfaDeepLinkBuffer', () {
  ZfaRouteState stateFor(String location) => ZfaRouteState(
    location: location,
    path: location,
    matchedLocation: location,
  );

  test('parks non-home states and replays them FIFO', () {
    final buffer = ZfaDeepLinkBuffer(homePath: '/');
    expect(buffer.park(stateFor('/a')), '/');
    expect(buffer.park(stateFor('/')), '/');
    expect(buffer.park(stateFor('/b')), '/');
    expect(
      buffer.pending.map((state) => state.location),
      <String>['/a', '/b'],
    );
    expect(buffer.hasPending, isTrue);
    expect(buffer.take()?.location, '/a');
    expect(buffer.take()?.location, '/b');
    expect(buffer.take(), isNull);
    expect(buffer.hasPending, isFalse);
  });
});

''';
