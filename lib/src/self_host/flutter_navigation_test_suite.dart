/// The root `zuraffa_flutter` navigation test suite (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';
import 'flutter_navigation_test_core.dart';
import 'flutter_navigation_test_routing.dart';

Library navigationTestLibrary() => Library(
  (b) => b
    ..directives.addAll([
      Directive.import('dart:async'),
      Directive.import('package:flutter/widgets.dart'),
      Directive.import('package:flutter_test/flutter_test.dart'),
      // `zuraffa_flutter` re-exports the kernel surface the test uses, so a
      // second import of `zuraffa` is an unnecessary_import under
      // `--fatal-infos`.
      Directive.import('package:zuraffa_flutter/zuraffa_flutter.dart'),
    ])
    ..body.addAll([
      Method(
        (m) => m
          ..name = 'main'
          ..returns = refer('void')
          ..body = const Code(_navigationTestBody),
      ),
      Class(
        (b) => b
          ..name = '_Refresh'
          ..modifier = ClassModifier.final$
          ..extend = refer('ChangeNotifier')
          ..docs.addAll([
            '/// A notifier the test can fire from outside the delegate.',
          ])
          ..methods.add(
            navMethod(
              'trigger',
              returns: refer('void'),
              body: const Code('notifyListeners();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_Counter'
          ..modifier = ClassModifier.final$
          ..extend = navFlutter('StatefulWidget')
          ..docs.addAll([
            '/// A stateful tab body: its count survives a tab switch only when',
            '/// the tab\'s navigator stays alive.',
          ])
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'label'
                      ..named = true
                      ..required = true
                      ..toThis = true,
                  ),
                ),
            ),
          )
          ..fields.add(navField('label', refer('String')))
          ..methods.add(
            navMethod(
              'createState',
              returns: refer('State<_Counter>'),
              override: true,
              body: const Code('return _CounterState();'),
            ),
          ),
      ),
      Class(
        (b) => b
          ..name = '_CounterState'
          ..modifier = ClassModifier.final$
          ..extend = navType('State', [refer('_Counter')])
          ..fields.add(
            navField(
              '_count',
              refer('int'),
              assignment: const Code('0'),
              finalField: false,
            ),
          )
          ..methods.add(
            navMethod(
              'build',
              returns: navFlutter('Widget'),
              required: [navParam('context', navFlutter('BuildContext'))],
              override: true,
              body: const Code(
                'return Column(\n'
                '  children: <Widget>[\n'
                "    Text('\${widget.label}:\$_count'),\n"
                '    GestureDetector(\n'
                '      onTap: () => setState(() => _count++),\n'
                "      child: const Text('increment'),\n"
                '    ),\n'
                '  ],\n'
                ');',
              ),
            ),
          ),
      ),
    ]),
);

/// The #1969 regression fragment: `ZfaAppRouter` used to keep scheduling
/// frames — `ZfaRouteInformationProvider.routerReportsNewRouteInformation`
/// re-reported its own route on every frame and notified, so the router
/// reprocessed and re-reported forever and `pumpAndSettle` timed out
/// (plain and tab-shell routers alike). The provider keeps a delegate
/// report-epoch counter and applies only sustained same-route,
/// same-epoch repeats silently, so the frame queue idles. These two tests
/// time out on the buggy runtime and settle with the fix.
const String navigationTestPumpSettleBody = '''
  // #1969: mounting a ZfaAppRouter and pumping must settle — the router
  // used to re-report the same route information every frame and never
  // idle the frame queue (both the plain and the tab-shell routers).
  Widget _zfaPumpSettleHost(ZfaRouterDelegate delegate) {
    final router = ZfaAppRouter(
      routerDelegate: delegate,
      routeInformationParser: const ZfaRouteInformationParser(),
      navigationPort: delegate,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Router.withConfig(config: router.routerConfig),
    );
  }

  testWidgets('ZfaAppRouter: plain router pumpAndSettle settles',
      (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'home',
          path: '/',
          builder: (_) => const Text('home'),
        ),
      ],
    );
    addTearDown(delegate.dispose);
    await tester.pumpWidget(_zfaPumpSettleHost(delegate));
    await tester.pumpAndSettle(const Duration(seconds: 15));
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('ZfaAppRouter: tab-shell router pumpAndSettle settles',
      (tester) async {
    final delegate = ZfaRouterDelegate(
      context: ZfaContext.root(),
      initialLocation: '/settings/profile',
      destinations: <ZfaDestination>[
        ZfaDestination(
          name: 'settings',
          path: '/settings',
          tabs: <ZfaTabDestination>[
            ZfaTabDestination(
              name: 'profile',
              path: '/settings/profile',
              builder: (_) => const Text('profile'),
            ),
            ZfaTabDestination(
              name: 'billing',
              path: '/settings/billing',
              builder: (_) => const Text('billing'),
            ),
          ],
        ),
      ],
    );
    addTearDown(delegate.dispose);
    await tester.pumpWidget(_zfaPumpSettleHost(delegate));
    await tester.pumpAndSettle(const Duration(seconds: 15));
    expect(find.text('profile'), findsOneWidget);
  });
''';

/// The delegate half of the suite: the pattern, parser, buffer and delegate
/// navigation contracts, followed by the routing half from
/// [navigationTestRoutingBody].
const String _navigationTestBody =
    '$navigationTestCoreBody$navigationTestRoutingBody'
    '$navigationTestPumpSettleBody';
