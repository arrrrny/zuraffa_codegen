part of 'zuraffa_flutter_testing.dart';

extension ZuraffaFlutterTestingTest on ZuraffaFlutterTestingEmitter {
  String _testFile(String coreVersion) => _file(
    coreVersion,
    Library((lib) {
      lib
        ..directives.addAll([
          Directive.import('dart:convert'),
          Directive.import('package:material_ui/material_ui.dart'),
          Directive.import('package:flutter_test/flutter_test.dart'),
          Directive.import(
            'package:zuraffa_flutter/zuraffa_flutter_testing.dart',
          ),
          // Issue 2736: the in-process widget backend is emitted under test/
          // and is NOT re-exported by the barrel (a lib/ export would put a
          // flutter_test-backed API in the published package), so the suite
          // reaches it with a relative import — it is co-located with the
          // suite in test/testing/ — while still importing the barrel above
          // for the backend-agnostic API.
          Directive.import('zfa_widget_e2e_driver.dart'),
        ])
        ..body.addAll([
          _mainFunction(),
          _widgetBackendFunction(),
          _vmBackendFunction(),
          _e2eSuiteFunction(),
          _productClass(),
          _productsConstant(),
          _fakeAppClass(),
          _fakeVmClientClass(),
          _harnessClass(),
          _harnessStateClass(),
        ]);
    }),
  );

  Method _mainFunction() => _method(
    'main',
    returns: 'void',
    docs: [
      '/// The emitted entrypoint\'s own suite.',
      '///',
      '/// The load-bearing test is the first one: ONE test function, run',
      '/// unchanged against the in-process widget backend and against the',
      '/// VM-service backend (over a fake VM client, the only fake in the',
      '/// test), so the two backends are provably interchangeable. The rest',
      '/// pin the URI normalization, the isolate discovery and the',
      '/// structured timeout.',
    ],
    body: r'''
  testWidgets('one E2E test runs green against both backends', (
    tester,
  ) async {
    await _runE2eSuite(await _widgetBackend(tester));
    await _runE2eSuite(await _vmBackend(tester));
  });

  group('VM Service URI', () {
    test('normalizes the http form flutter run prints', () {
      expect(
        zfaVmServiceWebSocketUri(
          Uri.parse('http://127.0.0.1:1234/abc=/'),
        ).toString(),
        'ws://127.0.0.1:1234/abc=/ws',
      );
    });

    test('keeps the ws form a tool connects with', () {
      expect(
        zfaVmServiceWebSocketUri(
          Uri.parse('ws://127.0.0.1:1234/abc=/ws'),
        ).toString(),
        'ws://127.0.0.1:1234/abc=/ws',
      );
    });

    test('rejects a URI that carries no VM service', () {
      expect(
        () => zfaVmServiceWebSocketUri(Uri.parse('file:///tmp/app')),
        throwsArgumentError,
      );
    });

    test('parses the flutter run banner', () {
      expect(
        zfaVmServiceUriFromFlutterRunOutput(
          'A Dart VM Service on Linux is available at: '
          'http://127.0.0.1:1234/abc=/',
        ),
        Uri.parse('http://127.0.0.1:1234/abc=/'),
      );
      expect(zfaVmServiceUriFromFlutterRunOutput('Launching...'), isNull);
    });
  });

  group('main Flutter isolate discovery', () {
    test('prefers ext.zuraffa, then main, then ext.flutter', () {
      const isolates = <ZfaVmIsolate>[
        ZfaVmIsolate(id: 'isolates/1', name: 'kernel-worker'),
        ZfaVmIsolate(id: 'isolates/2', name: 'app'),
        ZfaVmIsolate(
          id: 'isolates/3',
          name: 'main',
          extensionRPCs: <String>['ext.flutter.inspector'],
        ),
        ZfaVmIsolate(
          id: 'isolates/4',
          name: 'other',
          extensionRPCs: <String>['ext.zuraffa.describe'],
        ),
      ];
      expect(selectMainFlutterIsolate(isolates), 'isolates/4');
      expect(
        selectMainFlutterIsolate(
          isolates.where((isolate) => isolate.name != 'main'),
        ),
        'isolates/4',
      );
    });

    test('skips service isolates when nothing declares extensions', () {
      expect(
        selectMainFlutterIsolate(const <ZfaVmIsolate>[
          ZfaVmIsolate(id: 'isolates/1', name: 'vm-service'),
          ZfaVmIsolate(id: 'isolates/2', name: 'app'),
        ]),
        'isolates/2',
      );
      expect(
        selectMainFlutterIsolate(const <ZfaVmIsolate>[
          ZfaVmIsolate(id: 'isolates/1', name: 'vm-service'),
        ]),
        isNull,
      );
    });
  });

  testWidgets('a timeout reports route, contract ids and pending tasks', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(key: UniqueKey()));
    final app = _FakeApp()..pendingTasks = 1;
    final driver = ZfaWidgetE2eDriver(tester, probes: app.call);
    try {
      await driver.ui.waitFor(
        'zfa.missing',
        timeout: const Duration(milliseconds: 50),
      );
      fail('expected a ZfaE2eTimeout');
    } on ZfaE2eTimeout catch (timeout) {
      expect(timeout.route, '/');
      expect(timeout.pendingTasks, <String>['sync']);
      expect(timeout.visibleContractIds, contains('zfa.button.save'));
      expect(timeout.toString(), contains('route: /'));
    }
  });''',
  );

  Method _widgetBackendFunction() => _method(
    '_widgetBackend',
    async: true,
    returns: 'Future<ZfaE2eDriver>',
    required: [_positional('tester', 'WidgetTester')],
    body: '\n  await tester.pumpWidget(_Harness(key: UniqueKey()));\n  return ZfaWidgetE2eDriver(tester, probes: _FakeApp().call);',
  );

  Method _vmBackendFunction() => _method(
    '_vmBackend',
    async: true,
    returns: 'Future<ZfaE2eDriver>',
    required: [_positional('tester', 'WidgetTester')],
    body: '\n  await tester.pumpWidget(_Harness(key: UniqueKey()));\n  final app = _FakeApp();\n  final widgetDriver = ZfaWidgetE2eDriver(tester, probes: app.call);\n  return ZfaVmServiceE2eDriver.withClient(_FakeVmClient(app, widgetDriver));',
  );

  Method _e2eSuiteFunction() => _method(
    '_runE2eSuite',
    async: true,
    returns: 'Future<void>',
    required: [_positional('driver', 'ZfaE2eDriver')],
    docs: ['/// THE test: one function, every plane, both backends.'],
    body: r'''
  final described = await driver.describe();
  expect(described['route'], '/');

  const first = _Product(id: 'p1', name: 'Widget');
  const second = _Product(id: 'p2', name: 'Gadget');
  expect(await driver.seedStore(_products, const [first, second]), 2);
  final found = await driver.queryStore(_products);
  expect(found.map((product) => product.name), <String>['Widget', 'Gadget']);

  final dispatched = await driver.dispatch('RefreshProducts');
  expect(dispatched['accepted'], isTrue);

  await driver.navigate(
    '/details',
    pathParameters: <String, String>{'id': 'p1'},
  );
  expect((await driver.describe())['route'], '/details');
  await driver.waitForTaskIdle(
    taskName: 'sync',
    timeout: const Duration(seconds: 1),
  );

  await driver.ui.waitFor('zfa.button.save');
  expect(await driver.ui.readText('zfa.label.count'), '0');
  await driver.ui.tap('zfa.button.save');
  expect(await driver.ui.readText('zfa.label.count'), '1');

  await driver.ui.enterText('zfa.form.name', 'hello');
  await driver.ui.toggle('zfa.toggle.active');
  await driver.ui.select('zfa.select.color', 'blue');
  await driver.ui.scrollTo('zfa.button.far');

  final before = await driver.ui.tree();
  await driver.ui.tap('zfa.button.save');
  final diff = await driver.ui.diff(before: before);
  expect(diff.changed, contains('zfa.label.count'));
  await driver.ui.waitIdle();
  await driver.close();''',
  );
}

extension ZuraffaFlutterTestingXrayTest on ZuraffaFlutterTestingEmitter {
  /// The emitted widget test: proves the driver walks a real tree (plain
  /// widgets and an open `showDialog` overlay) and injects tap, text entry,
  /// scroll-into-view and frame-idle with no `Future.delayed` sleep.
  String _xrayTestFile(String coreVersion) => _file(
    coreVersion,
    _library(
      [
        Directive.import('package:material_ui/material_ui.dart'),
        Directive.import('package:flutter_test/flutter_test.dart'),
        Directive.import(
          'package:zuraffa_flutter/zuraffa_flutter_testing.dart',
        ),
      ],
      [
        Method((m) {
          m
            ..name = 'main'
            ..returns = refer('void');
          m.body = Code(r'''
  final tapCount = ValueNotifier<int>(0);
  final fieldController = TextEditingController();
  final scrollController = ScrollController();

  /// Drives a frame-dependent driver action under `flutter test`'s fake
  /// async by pumping frames until it settles — the driver waits on real
  /// frames (correct for a running app); the test advances them.
  Future<void> drive(WidgetTester tester, Future<void> Function() action) async {
    final future = action();
    for (var i = 0; i < 100; i++) {
      await tester.pump();
    }
    await future;
  }

  testWidgets('ZfaFlutterXrayDriver walks and injects a live tree',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                Text('host title', key: const ValueKey('contract:host.title')),
                ElevatedButton(
                  key: const ValueKey('contract:host.button'),
                  onPressed: () => tapCount.value++,
                  child: const Text('press'),
                ),
                TextField(
                  key: const ValueKey('contract:host.field'),
                  controller: fieldController,
                ),
                const SizedBox(height: 1200),
                Text('host bottom', key: const ValueKey('contract:host.bottom')),
              ],
            ),
          ),
        ),
      ),
    );
    final driver = const ZfaFlutterXrayDriver();
    final ids = (await driver.tree()).map((node) => node.contractId).toSet();
    expect(ids, contains('host.title'));
    expect(ids, contains('host.button'));
    expect(ids, contains('host.field'));
    expect(ids, contains('host.bottom'));

    await drive(tester, () => driver.tap('host.button'));
    await tester.pump();
    expect(tapCount.value, 1);

    await drive(tester, () => driver.enterText('host.field', 'hello'));
    await tester.pump();
    expect(fieldController.text, 'hello');

    await drive(tester, () => driver.scrollIntoView('host.bottom'));
    await drive(tester, () => driver.waitIdle());
    expect(scrollController.offset, greaterThan(0));
  });

  testWidgets('ZfaFlutterXrayDriver sees an open dialog overlay',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              key: const ValueKey('contract:host.open'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('dialog.confirm'),
                  actions: [
                    TextButton(
                      key: const ValueKey('contract:dialog.confirm'),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('ok'),
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    final driver = const ZfaFlutterXrayDriver();
    await drive(tester, () => driver.tap('host.open'));
    await tester.pumpAndSettle();
    final ids = (await driver.tree()).map((node) => node.contractId).toSet();
    expect(ids, contains('dialog.confirm'));
    await drive(tester, () => driver.tap('dialog.confirm'));
    await tester.pumpAndSettle();
    expect(find.text('dialog.confirm'), findsNothing);
  });
''');
        }),
      ],
    ),
  );
}
