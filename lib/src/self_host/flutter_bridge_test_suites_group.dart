/// The mount-test suites for the bridge names handled by this part, moved out
/// of `flutter_bridge_test_suites.dart` to satisfy the 500-line module ceiling
/// (the zero-budget baseline forbids recording them instead). The dispatcher in
/// `flutter_bridge_test_suites.dart` falls through to this part before the
/// generation-scoped tail; emitted output is byte-identical to the previous
/// single-switch form.
part of 'flutter_bridges.dart';

/// The emitted mount suites for the bridge names in this part, or `null` when
/// [widget] is not one of them.
String? _bridgeSmokeTestGroup(String widget) => switch (widget) {
  'ZfaStoreQueryBuilder' =>
    '''
testWidgets('ZfaStoreQueryBuilder renders loading, ready and failed slices',
    (tester) async {
  final controller = StreamController<List<_TestEntity>>();
  addTearDown(controller.close);
  final adapter = _StubStoreAdapter(controller);

  Widget build() => Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaStoreQueryBuilder<_TestEntity>(
          adapter: adapter,
          builder: (context, slice) {
            if (slice is AsyncSliceReady<List<_TestEntity>>) {
              return Text('ready:\${slice.data.length}');
            }
            if (slice is AsyncSliceFailed) {
              return const Text('failed');
            }
            return const Text('loading');
          },
        ),
      );

  await tester.pumpWidget(build());
  expect(find.text('loading'), findsOneWidget);

  controller.add(const [_TestEntity()]);
  await tester.pumpAndSettle();
  expect(find.text('ready:1'), findsOneWidget);

  controller.addError(StateError('boom'));
  await tester.pumpAndSettle();
  expect(find.text('failed'), findsOneWidget);
});
''',
  'ZfaWindowScope' =>
    '''
testWidgets(
  'ZfaWindowScope.of exposes the window id and maybeOf is null outside the '
  'scope',
  (tester) async {
    ZfaContainer container() => ZfaContainer(
          registry: ZfaTypeRegistry(),
          store: null,
          outboxStorage: InMemoryOutboxStorage(),
          reactionBus: ZfaReactionBus(),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaWindowScope(
          windowId: 'w1',
          container: container(),
          child: Builder(
            builder: (context) => Text(ZfaWindowScope.of(context).windowId),
          ),
        ),
      ),
    );
    expect(find.text('w1'), findsOneWidget);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) => Text(
            ZfaWindowScope.maybeOf(context) == null ? 'none' : 'some',
          ),
        ),
      ),
    );
    expect(find.text('none'), findsOneWidget);
  },
);

testWidgets(
  'ZfaWindowScope updates its dependents when the window id changes and '
  'stays stable on an identical scope',
  (tester) async {
    final container = ZfaContainer(
      registry: ZfaTypeRegistry(),
      store: null,
      outboxStorage: InMemoryOutboxStorage(),
      reactionBus: ZfaReactionBus(),
    );
    var builds = 0;
    final child = Builder(
      builder: (context) {
        builds++;
        return Text(ZfaWindowScope.of(context).windowId);
      },
    );
    Widget build(String windowId) => Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaWindowScope(
            windowId: windowId,
            container: container,
            child: child,
          ),
        );
    await tester.pumpWidget(build('w1'));
    expect(find.text('w1'), findsOneWidget);
    final buildsAfterFirst = builds;

    // A new window id notifies dependents and they render the new id.
    await tester.pumpWidget(build('w2'));
    expect(find.text('w2'), findsOneWidget);
    expect(
      builds,
      greaterThan(buildsAfterFirst),
      reason: 'a new window id must notify dependents',
    );

    // An identical scope (same container, same window id) must not rebuild
    // its dependents: updateShouldNotify returns false.
    final buildsAfterChange = builds;
    await tester.pumpWidget(build('w2'));
    expect(find.text('w2'), findsOneWidget);
    expect(
      builds,
      buildsAfterChange,
      reason: 'an identical window id must not notify dependents',
    );
  },
);
''',
  'ControlledWidget' =>
    '''
testWidgets(
  'ControlledWidget.value renders and rebuilds when the controller state changes',
  (tester) async {
    final controller = _StubController();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ControlledWidget.value(
          controller: controller,
          builder: (context, c) => Text('value \${c.state.value}'),
        ),
      ),
    );
    expect(find.text('value 0'), findsOneWidget);
    controller.state.value = 1;
    await tester.pump();
    expect(find.text('value 1'), findsOneWidget);
  },
);
''',
  'ZfaAppLifecycleBridge' =>
    '''
testWidgets(
  'ZfaAppLifecycleBridge mounts, calls onPause on paused and disposes cleanly',
  (tester) async {
    final tempDir = Directory.systemTemp.createTempSync('lifecycle_');
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });
    final bootstrapped = await tester.runAsync(() async {
      final bootstrapped = await ZuraffaBootstrap.run(
        descriptors: const [],
        persistence: ZfaPersistenceDescriptor.fileWal(
          directoryPath: tempDir.path,
        ),
      );
      expect(bootstrapped.errorOrNull, isNull);
      return bootstrapped.valueOrNull;
    });
    expect(bootstrapped, isNotNull);
    final bootstrap = bootstrapped!;

    try {
      var pauseCalls = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaAppLifecycleBridge(
            bootstrap: bootstrap,
            onPause: () async {
              pauseCalls++;
            },
            child: const Text('body'),
          ),
        ),
      );
      expect(find.text('body'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(pauseCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(pauseCalls, 1, reason: 'unmount must not re-fire onPause');
    } finally {
      await tester.runAsync(() => bootstrap.dispose());
    }
  },
);
''',
  'ZfaAppVersionGate' =>
    '''
testWidgets(
  'ZfaAppVersionGate renders its child while the version is allowed',
  (tester) async {
    AppVersionGateService gate(String current, String minimum) =>
        AppVersionGateService(
          market: const ZfaMarketContext(
            languageTag: 'en',
            countryCode: 'US',
            currencyCode: 'USD',
            timeZoneId: 'UTC',
            isRtl: false,
          ),
          currentVersion: current,
          policy: ZfaAppVersionPolicy(
            minimumSupportedVersion: minimum,
            latestVersion: current,
          ),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaAppVersionGate(
          gate: gate('2.0.0', '1.0.0'),
          child: const Text('allowed'),
        ),
      ),
    );
    expect(find.text('allowed'), findsOneWidget);
  },
);

testWidgets(
  'ZfaAppVersionGate renders the blocked slot when the version is blocked',
  (tester) async {
    AppVersionGateService gate(String current, String minimum) =>
        AppVersionGateService(
          market: const ZfaMarketContext(
            languageTag: 'en',
            countryCode: 'US',
            currencyCode: 'USD',
            timeZoneId: 'UTC',
            isRtl: false,
          ),
          currentVersion: current,
          policy: ZfaAppVersionPolicy(
            minimumSupportedVersion: minimum,
            latestVersion: current,
          ),
        );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaAppVersionGate(
          gate: gate('0.1.0', '1.0.0'),
          child: const Text('allowed'),
          blocked: (context, status) => Text('blocked:\$status'),
        ),
      ),
    );
    expect(find.text('allowed'), findsNothing);
    expect(
      find.text('blocked:AppVersionStatus.forceUpgradeRequired'),
      findsOneWidget,
    );
  },
);
''',
  'ZfaFeatureFlagBuilder' =>
    '''
testWidgets(
  'ZfaFeatureFlagBuilder renders orElse for a missing flag',
  (tester) async {
    final service = FeatureFlagService(
      market: const ZfaMarketContext(
        languageTag: 'en',
        countryCode: 'US',
        currencyCode: 'USD',
        timeZoneId: 'UTC',
        isRtl: false,
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaFeatureFlagBuilder(
          service: service,
          flag: 'absent',
          orElse: 'orElse',
          builder: (context, value) => Text('value:\$value'),
        ),
      ),
    );
    expect(find.text('value:orElse'), findsOneWidget);
  },
);

testWidgets(
  'ZfaFeatureFlagBuilder rebuilds when the flag is set',
  (tester) async {
    final service = FeatureFlagService(
      market: const ZfaMarketContext(
        languageTag: 'en',
        countryCode: 'US',
        currencyCode: 'USD',
        timeZoneId: 'UTC',
        isRtl: false,
      ),
      defaults: [const ZfaFeatureFlag(key: 'feat', boolValue: false)],
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaFeatureFlagBuilder(
          service: service,
          flag: 'feat',
          builder: (context, value) => Text('value:\$value'),
        ),
      ),
    );
    expect(find.text('value:false'), findsOneWidget);

    service.applySnapshot([const ZfaFeatureFlag(key: 'feat', boolValue: true)]);
    await tester.pump();
    expect(find.text('value:true'), findsOneWidget);
  },
);
''',
  'ZfaIntentShortcuts' =>
    '''
testWidgets(
  'ZfaIntentShortcuts dispatches the bound intent through the enclosing '
  'ControlledWidget',
  (tester) async {
    final controller = _StubController();
    // A focus handle the test owns: the bridge's own Focus has no external
    // focusNode (autofocus:false leaves it unfocused), so the test focuses a
    // focusable child it controls to put the subtree in the focus tree.
    final subtreeFocus = FocusNode();
    addTearDown(subtreeFocus.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ControlledWidget.value(
          controller: controller,
          builder: (context, c) => ZfaIntentShortcuts<_StubController>(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): () =>
                  const _MyIntent(),
            },
            child: Focus(
              focusNode: subtreeFocus,
              child: const Text('target'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('target'), findsOneWidget);
    expect(controller.dispatched, isEmpty);

    // The bridge defaults autofocus:false, so the subtree is not focused yet
    // and the key event would never reach the bindings. Focus the subtree
    // explicitly so the dispatch exercises the real binding path.
    subtreeFocus.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(controller.dispatched, hasLength(1));
    expect(controller.dispatched.single, isA<_MyIntent>());
  },
);
  testWidgets(
    'ZfaIntentShortcuts autofocus defaults to false and honours autofocus: true',
    (tester) async {
      Widget wrap({bool? autofocus}) => Directionality(
        textDirection: TextDirection.ltr,
        child: ControlledWidget.value(
          controller: _StubController(),
          builder: (context, c) => autofocus == null
              ? ZfaIntentShortcuts<_StubController>(
                  bindings: const <ShortcutActivator, ZorphyIntentBase Function()>{},
                  child: const Text('target'),
                )
              : ZfaIntentShortcuts<_StubController>(
                  bindings: const <ShortcutActivator, ZorphyIntentBase Function()>{},
                  autofocus: true,
                  child: const Text('target'),
                ),
        ),
      );

      await tester.pumpWidget(wrap());
      expect(
        tester
            .widget<Focus>(find
                .ancestor(
                  of: find.text('target'),
                  matching: find.byType(Focus),
                )
                .first)
            .autofocus,
        isFalse,
        reason: 'autofocus must default to false',
      );

      await tester.pumpWidget(wrap(autofocus: true));
      expect(
        tester
            .widget<Focus>(find
                .ancestor(
                  of: find.text('target'),
                  matching: find.byType(Focus),
                )
                .first)
            .autofocus,
        isTrue,
        reason: 'autofocus: true must focus',
      );
    },
  );
''',
  'ZfaPlatformMenuBar' =>
    '''
testWidgets(
  'ZfaPlatformMenuBar renders its child above the menu entries',
  (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaPlatformMenuBar(
          entries: [
            ZfaMenuEntry(
              label: 'File',
              items: [
                ZfaMenuEntry(label: 'Open', onSelected: () {}),
                ZfaMenuEntry(label: 'Quit', onSelected: () {}),
              ],
            ),
            ZfaMenuEntry(label: 'Edit', onSelected: () {}),
          ],
          child: const Text('content'),
        ),
      ),
    );
    expect(find.text('content'), findsOneWidget);
    expect(find.byType(PlatformMenuBar), findsOneWidget);
  },
);
  testWidgets(
    'ZfaPlatformMenuBar renders a leaf entry as a bare top-level item, '
    'not a same-label submenu',
    (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaPlatformMenuBar(
            entries: [
              ZfaMenuEntry(label: 'File', items: [
                ZfaMenuEntry(label: 'Open', onSelected: () {}),
              ]),
              ZfaMenuEntry(label: 'Edit', onSelected: () {}),
            ],
            child: const Text('content'),
          ),
        ),
      );
      final bar = tester.widget<PlatformMenuBar>(find.byType(PlatformMenuBar));
      expect(bar.menus, hasLength(2));
      // A leaf must be a bare top-level item — not a PlatformMenu wrapping a
      // same-label child (the #189 redundant submenu).
      final leaf = bar.menus[1];
      expect(leaf, isA<PlatformMenuItem>());
      expect(leaf, isNot(isA<PlatformMenu>()));
      expect(leaf.label, 'Edit');
      // A submenu entry stays a PlatformMenu carrying its items.
      final file = bar.menus[0];
      expect(file, isA<PlatformMenu>());
      expect(file.label, 'File');
      expect((file as PlatformMenu).menus, hasLength(1));
      expect(file.menus.single.label, 'Open');
    },
  );
''',
  _ => null,
};
