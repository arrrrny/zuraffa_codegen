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
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..optionalParameters.add(
            Parameter(
              (p) => p
                ..name = 'initialLocation'
                ..named = true
                ..required = true
                ..type = refer('String'),
            ),
          )
          ..initializers.add(
            refer('_value')
                .assign(
                  refer('ValueNotifier').newInstance(
                    [
                      refer('RouteInformation').newInstance([], {
                        'uri': refer('Uri')
                            .property('tryParse')
                            .call([refer('initialLocation')])
                            .ifNullThen(refer('Uri').call([])),
                      }),
                    ],
                    {},
                    [refer('RouteInformation')],
                  ),
                )
                .code,
          )
          ..docs.addAll([
            '/// Creates the provider, booting on [initialLocation].',
          ]),
      ),
    )
    ..fields.add(
      navField(
        '_value',
        navType('ValueNotifier', [navType('RouteInformation')]),
      ),
    )
    ..methods.addAll([
      navGetter(
        'value',
        navType('RouteInformation'),
        const Code('return _value.value;'),
        override: true,
      ),
      navMethod(
        'addListener',
        returns: refer('void'),
        required: [navParam('listener', navFlutter('VoidCallback'))],
        override: true,
        body: const Code('_value.addListener(listener);'),
      ),
      navMethod(
        'removeListener',
        returns: refer('void'),
        required: [navParam('listener', navFlutter('VoidCallback'))],
        override: true,
        body: const Code('_value.removeListener(listener);'),
      ),
      navMethod(
        'setRouteInformation',
        returns: refer('void'),
        required: [navParam('routeInformation', navType('RouteInformation'))],
        body: const Code('_value.value = routeInformation;'),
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
        body: const Code('_value.value = routeInformation;'),
      ),
      navMethod(
        'dispose',
        returns: refer('void'),
        body: const Code('_value.dispose();'),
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
