/// The tab shell, route-information provider and app router emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The shell and the router bundle the delegate is mounted through.
List<Spec> flutterNavigationShellBody() => <Spec>[
  _tabShellNavigatorClass(),
  _routeInformationProviderClass(),
  _appRouterClass(),
];

Class _tabShellNavigatorClass() {
  final navigatorKey = navType('GlobalKey', [navType('NavigatorState')]);
  final observers = navType('List', [navType('NavigatorObserver')]);
  return Class(
    (b) => b
      ..name = 'ZfaTabShellNavigator'
      ..modifier = ClassModifier.final$
      ..extend = navFlutter('StatelessWidget')
      ..docs.addAll([
        '/// Keeps one [Navigator] alive per tab, so each tab keeps its own',
        '/// back stack and scroll state across switches.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              navKey(),
              navNamedToThis('tabs'),
              navNamedToThis('currentIndex'),
              navNamedToThis('state'),
              navNamedDefault(
                'branchStates',
                navType('List', [refer('ZfaRouteState')]),
                const Code('const <ZfaRouteState>[]'),
              ),
              navNamedToThis('navigatorKeys'),
              navNamedToThis('onTabSelected', required: false),
              navNamedDefault(
                'observers',
                observers,
                const Code('const <NavigatorObserver>[]'),
              ),
            ]),
        ),
      )
      ..fields.addAll([
        navField(
          'tabs',
          navType('List', [refer('ZfaTabDestination')]),
          docs: ['/// The tab destinations.'],
        ),
        navField(
          'currentIndex',
          refer('int'),
          docs: ['/// The tab shown now.'],
        ),
        navField(
          'state',
          refer('ZfaRouteState'),
          docs: ['/// The route state every tab builds from.'],
        ),
        navField(
          'branchStates',
          navType('List', [refer('ZfaRouteState')]),
          docs: [
            '/// The resolved state of each tab branch, in [tabs] order: a',
            '/// branch builds from its own match, never from the shell\'s',
            '/// current location.',
            '///',
            '/// Defaults to empty: a caller with no resolved branches',
            '/// builds every tab from [state].',
          ],
        ),
        navField(
          'navigatorKeys',
          navType('Map', [refer('String'), navigatorKey]),
          docs: ['/// One stable navigator key per tab name.'],
        ),
        navField(
          'onTabSelected',
          navNullable(navType('ValueChanged', [refer('int')])),
          docs: ['/// Called when a tab is selected.'],
        ),
        navField(
          'observers',
          observers,
          docs: ['/// Observers every tab navigator receives.'],
        ),
      ])
      ..methods.addAll([
        navMethod(
          'select',
          returns: refer('void'),
          required: [navParam('index', refer('int'))],
          body: const Code('onTabSelected?.call(index);'),
          docs: ['/// Selects [index] through the owning delegate.'],
        ),
        navMethod(
          'build',
          returns: navFlutter('Widget'),
          required: [navParam('context', navFlutter('BuildContext'))],
          override: true,
          body: const Code(
            'final index = tabs.isEmpty ? 0 : currentIndex.clamp(0, tabs.length - 1);\n'
            'return IndexedStack(\n'
            '  index: index,\n'
            '  children: <Widget>[\n'
            '    for (var branch = 0; branch < tabs.length; branch++)\n'
            '      Navigator(\n'
            '        key: navigatorKeys[tabs[branch].name],\n'
            '        observers: observers,\n'
            '        pages: <Page<Object?>>[\n'
            '          ZfaPage<void>(\n'
            '            key: ValueKey<String>(tabs[branch].name),\n'
            '            child: Builder(\n'
            '              builder: (context) => tabs[branch].builder(\n'
            '                branch < branchStates.length\n'
            '                    ? branchStates[branch]\n'
            '                    : state,\n'
            '              ),\n'
            '            ),\n'
            '          ),\n'
            '        ],\n'
            '        onDidRemovePage: (page) {},\n'
            '      ),\n'
            '  ],\n'
            ');',
          ),
        ),
      ]),
  );
}

/// `ZfaRouteInformationProvider`.
Class _routeInformationProviderClass() => Class(
  (b) => b
    ..name = 'ZfaRouteInformationProvider'
    ..modifier = ClassModifier.final$
    ..extend = navType('RouteInformationProvider')
    ..docs.addAll([
      '/// A [RouteInformationProvider] over one initial location.',
      '///',
      '/// The engine owns the provider (a `RouterConfig` asserts the',
      '/// provider and the parser are present together), and an OS intent',
      '/// pushes a location in through [setRouteInformation].',
      '///',
      '/// [routerReportsNewRouteInformation] is how the router echoes its own',
      '/// current configuration back. Echoing the same route with no delegate',
      '/// change used to notify on every re-report, which made the router',
      '/// reprocess and re-report forever and never idle the frame queue',
      '/// (issue #1969: `pumpAndSettle` timed out). Sustained repeats of the',
      '/// same route with no intervening delegate notify are applied silently,',
      '/// while the first few bootstrap reports and every report after a',
      '/// delegate change still notify, so real navigation and tab shells are',
      '/// unaffected.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..optionalParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'initialLocation'
                ..named = true
                ..required = true
                ..type = refer('String'),
            ),
            Parameter(
              (p) => p
                ..name = 'epochSource'
                ..named = true
                ..type = navNullable(navType('int Function()')),
            ),
          ])
          ..initializers.addAll([
            refer('_current')
                .assign(
                  refer('RouteInformation').newInstance([], {
                    'uri': refer('Uri')
                        .property('tryParse')
                        .call([refer('initialLocation')])
                        .ifNullThen(refer('Uri').call([])),
                  }),
                )
                .code,
            refer('_notifier')
                .assign(
                  refer('ValueNotifier')
                      .newInstance([literal(0)], {}, [refer('int')]),
                )
                .code,
          ])
          ..body = Code('_epochSource = epochSource;')
          ..docs.addAll([
            '/// Creates the provider, booting on [initialLocation].',
          ]),
      ),
    )
    ..fields.addAll([
      navField('_current', navType('RouteInformation'), finalField: false),
      navField('_notifier', navType('ValueNotifier', [navType('int')])),
      navField(
        '_epochSource',
        navNullable(navType('int Function()')),
        finalField: false,
      ),
      navField('_lastEpoch', navNullable(navType('int')), finalField: false),
      navField(
        '_lastReported',
        navNullable(navType('RouteInformation')),
        finalField: false,
      ),
      navField(
        '_sameRun',
        refer('int'),
        assignment: const Code('0'),
        finalField: false,
      ),
    ])
    ..methods.addAll([
      navGetter(
        'value',
        navType('RouteInformation'),
        const Code('return _current;'),
        override: true,
      ),
      navMethod(
        'addListener',
        returns: refer('void'),
        required: [navParam('listener', navFlutter('VoidCallback'))],
        override: true,
        body: const Code('_notifier.addListener(listener);'),
      ),
      navMethod(
        'removeListener',
        returns: refer('void'),
        required: [navParam('listener', navFlutter('VoidCallback'))],
        override: true,
        body: const Code('_notifier.removeListener(listener);'),
      ),
      navMethod(
        'setRouteInformation',
        returns: refer('void'),
        required: [navParam('routeInformation', navType('RouteInformation'))],
        body: const Code(
          '_current = routeInformation;\n'
          '_notifier.value++;\n'
          '_lastReported = routeInformation;\n'
          '_lastEpoch = _epochSource?.call();\n'
          '_sameRun = 0;',
        ),
        docs: ['/// Pushes an OS location into the router.'],
      ),
      navMethod(
        'routerReportsNewRouteInformation',
        returns: refer('void'),
        required: [navParam('routeInformation', navType('RouteInformation'))],
        named: [
          Parameter(
            (p) => p
              ..name = 'type'
              ..named = true
              ..type = navType('RouteInformationReportingType')
              ..defaultTo = const Code(
                'RouteInformationReportingType.navigate',
              ),
          ),
        ],
        override: true,
        body: const Code(
          'final last = _lastReported;\n'
          'final epochSource = _epochSource;\n'
          'final redundant = last != null &&\n'
          '    last.uri == routeInformation.uri &&\n'
          '    last.uri.query == routeInformation.uri.query &&\n'
          '    last.state == routeInformation.state &&\n'
          '    epochSource != null &&\n'
          '    epochSource() == _lastEpoch;\n'
          'if (redundant) {\n'
          '  _sameRun++;\n'
          '  if (_sameRun > 3) {\n'
          '    // Sustained re-report of the same route with no delegate change: '
          'the #1969 loop.\n'
          '    // Apply the value silently (no notify/reprocess) to break the\n'
          '    // never-idle frame queue; real navigation and tab shells notify\n'
          '    // on their bootstrap and post-commit reports.\n'
          '    _current = routeInformation;\n'
          '    return;\n'
          '  }\n'
          '} else {\n'
          '  _sameRun = 1;\n'
          '}\n'
          '_current = routeInformation;\n'
          '_notifier.value++;\n'
          '_lastReported = routeInformation;\n'
          '_lastEpoch = _epochSource?.call();',
        ),
      ),
      navMethod(
        'dispose',
        returns: refer('void'),
        body: const Code('_notifier.dispose();'),
        docs: ['/// Releases the wrapped value notifier.'],
      ),
    ]),
);

/// `ZfaAppRouter`.
Class _appRouterClass() => Class(
  (b) => b
    ..name = 'ZfaAppRouter'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// The three pieces a [RouterConfig] needs plus the kernel navigation',
      '/// port.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..optionalParameters.addAll([
            navNamedToThis('routerDelegate'),
            navNamedToThis('routeInformationParser'),
            navNamedToThis('navigationPort'),
          ])
          ..initializers.add(
            const Code(
              'routerConfig = RouterConfig<ZfaRouteState>(\n'
              '  routeInformationProvider: ZfaRouteInformationProvider(\n'
              '    initialLocation: routerDelegate.currentState.location,\n'
              '    epochSource: () => routerDelegate.reportEpoch,\n'
              '  ),\n'
              '  routeInformationParser: routeInformationParser,\n'
              '  routerDelegate: routerDelegate,\n'
              ')',
            ),
          )
          ..docs.addAll(['/// Creates the router bundle.']),
      ),
    )
    ..fields.addAll([
      navField(
        'routerDelegate',
        refer('ZfaRouterDelegate'),
        docs: ['/// The delegate rendering the page stack.'],
      ),
      navField(
        'routeInformationParser',
        refer('ZfaRouteInformationParser'),
        docs: ['/// The OS route-information parser.'],
      ),
      navField(
        'navigationPort',
        refer('ZfaNavigationPort'),
        docs: ['/// The kernel port over [routerDelegate].'],
      ),
      navField(
        'routerConfig',
        navType('RouterConfig', [refer('ZfaRouteState')]),
        docs: ['/// The bundle in the shape `MaterialApp.router` consumes.'],
      ),
    ])
    ..methods.add(
      navMethod(
        'dispose',
        returns: refer('void'),
        body: const Code(
          'final provider = routerConfig.routeInformationProvider;\n'
          'if (provider is ZfaRouteInformationProvider) {\n'
          '  provider.dispose();\n'
          '}',
        ),
        docs: [
          '/// Releases the route-information provider this bundle owns.',
          '///',
          '/// The delegate is the caller\'s: it is passed in, so the caller',
          '/// disposes it.',
        ],
      ),
    ),
);

/// The root test suite covering the navigation engine.
