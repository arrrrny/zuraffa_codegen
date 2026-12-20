/// The ZfaRouterDelegate emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_port.dart';
import 'flutter_navigation_support.dart';

/// The delegate and the small match types it returns.
List<Spec> flutterNavigationRouterBody() => <Spec>[
  _maxRedirectsConst(),
  _routerDelegateClass(),
  _navigationModeEnum(),
  _namedMatchClass(),
  _resolvedMatchClass(),
  _stackEntryClass(),
];

/// The bound on chained guard redirects.
Field _maxRedirectsConst() => Field(
  (f) => f
    ..name = '_maxRedirects'
    ..modifier = FieldModifier.constant
    ..type = refer('int')
    ..assignment = const Code('10')
    ..docs.addAll([
      '/// The bound on chained guard redirects: a redirect target runs',
      '/// its own guard, and A -> B -> A ends here instead of looping.',
    ]),
);

Class _routerDelegateClass() {
  final navigatorKey = navType('GlobalKey', [navType('NavigatorState')]);
  final observers = navType('List', [navType('NavigatorObserver')]);
  return Class(
    (b) => b
      ..name = 'ZfaRouterDelegate'
      ..modifier = ClassModifier.final$
      ..extend = navType('RouterDelegate', [refer('ZfaRouteState')])
      ..mixins.addAll([
        refer('ChangeNotifier'),
        navType('PopNavigatorRouterDelegateMixin', [refer('ZfaRouteState')]),
      ])
      ..implements.add(refer('ZfaNavigationPort'))
      ..docs.addAll([
        '/// The Navigator 2.0 router delegate: the page stack, the guard',
        '/// redirects and the kernel\'s [ZfaNavigationPort] over them.',
        '///',
        '/// One [Navigator] renders the stack; every tab shell hosts one',
        '/// nested [Navigator] per tab behind an [IndexedStack], so each tab',
        '/// keeps its own back stack and scroll state.',
      ])
      ..constructors.add(_routerDelegateConstructor(navigatorKey, observers))
      ..fields.addAll([
        navField(
          'context',
          refer('ZfaContext'),
          docs: [
            '/// The caller\'s context every port call is checked against.',
          ],
        ),
        navField('_destinations', navType('List', [refer('ZfaDestination')])),
        navField(
          '_destinationPatterns',
          navType('Map', [refer('ZfaDestination'), refer('ZfaRoutePattern')]),
        ),
        navField(
          '_tabPatterns',
          navType('Map', [
            refer('ZfaTabDestination'),
            refer('ZfaRoutePattern'),
          ]),
        ),
        navField(
          'homePath',
          refer('String'),
          docs: [
            '/// The location treated as home (the parked deep links\'',
            '/// placeholder).',
          ],
        ),
        navField(
          'initialLocation',
          navNullable(refer('String')),
          docs: [
            '/// The location the router boots on, when the app overrides home.',
          ],
        ),
        navField(
          'isReady',
          navNullable(navFunction(refer('bool'), const [])),
          docs: [
            '/// Whether the app\'s composition is mounted; while false, deep',
            '/// links park.',
          ],
        ),
        navField(
          'refreshListenable',
          navNullable(refer('Listenable')),
          docs: [
            '/// Fires when readiness (or any parked-link trigger) flips.',
          ],
        ),
        navField(
          'notFoundPath',
          navNullable(refer('String')),
          docs: ['/// The fallback path for an unmatched location.'],
        ),
        navField(
          'observers',
          observers,
          docs: ['/// Observers every nested navigator receives.'],
        ),
        navField('_navigatorKey', navigatorKey),
        navField('_deepLinks', refer('ZfaDeepLinkBuffer')),
        navField(
          '_replaying',
          refer('bool'),
          assignment: const Code('false'),
          finalField: false,
        ),
        navField(
          '_stack',
          navType('List', [refer('_StackEntry')]),
          assignment: const Code('<_StackEntry>[]'),
        ),
        navField(
          '_nextStackId',
          refer('int'),
          assignment: const Code('0'),
          finalField: false,
        ),
        navField(
          '_states',
          navType('StreamController', [refer('ZfaRouteState')]),
          assignment: const Code('StreamController<ZfaRouteState>.broadcast()'),
        ),
        navField(
          '_tabKeys',
          navType('Map', [refer('String'), navigatorKey]),
          assignment: const Code('<String, GlobalKey<NavigatorState>>{}'),
        ),
        navField(
          '_currentTab',
          refer('int'),
          assignment: const Code('0'),
          finalField: false,
        ),
        navField(
          '_selectionSerial',
          refer('int'),
          assignment: const Code('0'),
          finalField: false,
        ),
        navField(
          '_disposed',
          refer('bool'),
          assignment: const Code('false'),
          finalField: false,
        ),
      ])
      ..methods.addAll([
        navGetter(
          'navigatorKey',
          navNullable(navigatorKey),
          const Code('return _navigatorKey;'),
          override: true,
        ),
        navGetter(
          'currentConfiguration',
          refer('ZfaRouteState'),
          const Code('return currentState;'),
          override: true,
        ),
        navGetter(
          'currentState',
          refer('ZfaRouteState'),
          const Code('return _stack.last.state;'),
          override: true,
        ),
        navGetter(
          'stateStream',
          navType('Stream', [refer('ZfaRouteState')]),
          const Code('return _states.stream;'),
          override: true,
        ),
        navGetter(
          'windowStates',
          navType('List', [refer('ZfaRouteState')]),
          const Code(
            'return List<ZfaRouteState>.unmodifiable('
            '<ZfaRouteState>[currentState]);',
          ),
          override: true,
          docs: ['/// A single-window host answers the one state it is on.'],
        ),
        navGetter(
          'currentTab',
          refer('int'),
          const Code('return _currentTab;'),
          docs: ['/// The tab index the current shell shows.'],
        ),
        navMethod(
          'tabNavigatorKey',
          returns: navigatorKey,
          required: [navParam('tab', refer('String'))],
          body: const Code(
            'return _tabKeys.putIfAbsent(tab, () => GlobalKey<NavigatorState>());',
          ),
          docs: [
            '/// The key of [tab]\'s nested navigator, stable across shell',
            '/// rebuilds.',
          ],
        ),
        ...navigationPortMethods(),
        ...tabShellMethods(),
        navMethod(
          'build',
          returns: navFlutter('Widget'),
          required: [navParam('context', navFlutter('BuildContext'))],
          override: true,
          body: const Code(
            'return Navigator(\n'
            '  key: navigatorKey,\n'
            '  observers: observers,\n'
            '  pages: <Page<Object?>>[\n'
            '    for (var index = 0; index < _stack.length; index++)\n'
            '      ZfaPage<void>(\n'
            '        key: ValueKey<String>(_pageKey(_stack[index])),\n'
            '        child: _buildEntry(_stack[index].state),\n'
            '      ),\n'
            '  ],\n'
            '  onDidRemovePage: (page) {\n'
            '    if (_stack.length <= 1) {\n'
            '      return;\n'
            '    }\n'
            '    final key = page.key;\n'
            '    if (key is! ValueKey<String>) {\n'
            '      return;\n'
            '    }\n'
            '    // Remove only the entry the navigator actually removed: a\n'
            '    // delegate-side pop already shrank the stack, and removing\n'
            '    // again here would pop a second route.\n'
            '    for (var index = _stack.length - 1; index >= 0; index--) {\n'
            '      if (ValueKey<String>(_pageKey(_stack[index])) != key) {\n'
            '        continue;\n'
            '      }\n'
            '      _stack.removeAt(index);\n'
            '      _currentTab = _tabIndexFor(currentState) ?? _currentTab;\n'
            '      _notify();\n'
            '      return;\n'
            '    }\n'
            '  },\n'
            ');',
          ),
        ),
        navMethod(
          '_pageKey',
          returns: refer('String'),
          required: [navParam('entry', refer('_StackEntry'))],
          docs: [
            '/// A page key unique per stack entry, stable for that',
            '/// entry\'s whole life: the entry\'s id, never its position,',
            '/// so removing a middle route never renumbers the entries',
            '/// above it (a renumbered key recreates a live route).',
          ],
          body: const Code(
            "return '\${entry.id}:\${_shellOf(entry.state)?.path ?? entry.state.location}';",
          ),
        ),
        navMethod(
          '_buildEntry',
          returns: navFlutter('Widget'),
          required: [navParam('state', refer('ZfaRouteState'))],
          body: const Code(
            'final destination = _destinationFor(state);\n'
            'if (destination == null) {\n'
            '  return const SizedBox.shrink();\n'
            '}\n'
            'if (!destination.isTabShell) {\n'
            '  return destination.builder?.call(state) ?? const SizedBox.shrink();\n'
            '}\n'
            'final shell = ZfaTabShellNavigator(\n'
            '  tabs: destination.tabs,\n'
            '  currentIndex: _currentTab,\n'
            '  state: state,\n'
            '  branchStates: <ZfaRouteState>[\n'
            '    for (final tab in destination.tabs) _branchState(state, tab),\n'
            '  ],\n'
            '  navigatorKeys: <String, GlobalKey<NavigatorState>>{\n'
            '    for (final tab in destination.tabs)\n'
            '      tab.name: tabNavigatorKey(tab.name),\n'
            '  },\n'
            '  onTabSelected: _selectTab,\n'
            '  observers: observers,\n'
            ');\n'
            'final wrapper = destination.tabShellBuilder;\n'
            'return wrapper == null ? shell : wrapper(shell);',
          ),
        ),
        navMethod(
          'dispose',
          returns: navType('Future', [refer('void')]),
          override: true,
          async: true,
          body: const Code(
            'if (_disposed) {\n'
            '  return;\n'
            '}\n'
            '_disposed = true;\n'
            'refreshListenable?.removeListener(_replayDeepLinks);\n'
            'await _states.close();\n'
            'super.dispose();',
          ),
          docs: [
            '/// Releases the state stream and the refresh listener.',
            '///',
            '/// [ZfaNavigationPort] declares this `Future<void>` (a host awaits',
            '/// the teardown), which also satisfies the `void`',
            '/// [ChangeNotifier.dispose] it overrides.',
          ],
        ),
      ]),
  );
}

/// The [ZfaRouterDelegate] constructor.
Constructor _routerDelegateConstructor(
  Reference navigatorKey,
  Reference observers,
) => Constructor(
  (c) => c
    ..optionalParameters.addAll([
      navNamedToThis('context'),
      Parameter(
        (p) => p
          ..name = 'destinations'
          ..named = true
          ..required = true
          ..type = navType('List', [refer('ZfaDestination')]),
      ),
      navNamedDefault('homePath', refer('String'), const Code("'/'")),
      navNamedToThis('initialLocation', required: false),
      navNamedToThis('isReady', required: false),
      navNamedToThis('refreshListenable', required: false),
      navNamedToThis('notFoundPath', required: false),
      Parameter(
        (p) => p
          ..name = 'navigatorKey'
          ..named = true
          ..type = navNullable(navigatorKey),
      ),
      navNamedDefault(
        'observers',
        observers,
        const Code('const <NavigatorObserver>[]'),
      ),
    ])
    ..initializers.addAll([
      const Code(
        '_destinations = List<ZfaDestination>.unmodifiable(destinations)',
      ),
      const Code(
        '_destinationPatterns = <ZfaDestination, ZfaRoutePattern>{\n'
        '  for (final destination in destinations)\n'
        '    destination: ZfaRoutePattern(destination.path),\n'
        '}',
      ),
      const Code(
        '_tabPatterns = <ZfaTabDestination, ZfaRoutePattern>{\n'
        '  for (final destination in destinations)\n'
        '    for (final tab in destination.tabs) tab: ZfaRoutePattern(tab.path),\n'
        '}',
      ),
      const Code('_navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>()'),
      const Code('_deepLinks = ZfaDeepLinkBuffer(homePath: homePath)'),
    ])
    ..body = Block.of([
      const Code('final initial = _resolve(initialLocation ?? homePath);'),
      const Code('_stack.add(_StackEntry(_nextStackId++, initial.state));'),
      const Code('_currentTab = initial.tabIndex ?? 0;'),
      const Code('refreshListenable?.addListener(_replayDeepLinks);'),
    ])
    ..docs.addAll(['/// Creates the delegate.']),
);

/// `_NavigationMode`.

Enum _navigationModeEnum() => Enum(
  (b) => b
    ..name = '_NavigationMode'
    ..docs.addAll([
      '/// The navigation modes a [ZfaNavigationPort] call maps to.',
    ])
    ..values.addAll([
      EnumValue((v) => v..name = 'go'),
      EnumValue((v) => v..name = 'push'),
      EnumValue((v) => v..name = 'replace'),
    ]),
);

/// `_NamedMatch`.
Class _namedMatchClass() => Class(
  (b) => b
    ..name = '_NamedMatch'
    ..modifier = ClassModifier.final$
    ..docs.addAll(['/// A named destination resolved from a name.'])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..requiredParameters.addAll([
            navParam('pattern', refer('ZfaRoutePattern')),
            navParam('tabIndex', navNullable(refer('int'))),
          ])
          ..initializers.addAll([
            const Code('pattern = pattern'),
            const Code('tabIndex = tabIndex'),
          ]),
      ),
    )
    ..fields.addAll([
      navField('pattern', refer('ZfaRoutePattern')),
      navField('tabIndex', navNullable(refer('int'))),
    ]),
);

/// `_ResolvedMatch`.
Class _resolvedMatchClass() => Class(
  (b) => b
    ..name = '_ResolvedMatch'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// A location resolved to its kernel state and guard redirect.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..requiredParameters.addAll([
            navParam('state', refer('ZfaRouteState')),
            navParam(
              'redirect',
              navNullable(
                navFunction(navType('Future', [navNullable(refer('String'))]), [
                  refer('ZfaRouteState'),
                  refer('ZfaContext'),
                ]),
              ),
            ),
            navParam('tabIndex', navNullable(refer('int'))),
          ])
          ..initializers.addAll([
            const Code('state = state'),
            const Code('redirect = redirect'),
            const Code('tabIndex = tabIndex'),
          ]),
      ),
    )
    ..fields.addAll([
      navField('state', refer('ZfaRouteState')),
      navField(
        'redirect',
        navNullable(
          navFunction(navType('Future', [navNullable(refer('String'))]), [
            refer('ZfaRouteState'),
            refer('ZfaContext'),
          ]),
        ),
      ),
      navField(
        'tabIndex',
        navNullable(refer('int')),
        docs: [
          '/// The tab the match resolved to, or `null` for a shell/plain',
          '/// route.',
        ],
      ),
    ]),
);

/// `_StackEntry`: one page on the stack with an identity that outlives
/// its position.
Class _stackEntryClass() => Class(
  (b) => b
    ..name = '_StackEntry'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// One page on the stack: a stable identity plus its route state.',
      '///',
      '/// The page key derives from [id], never from the entry\'s index,',
      '/// so removing a middle route does not renumber the entries above',
      '/// it (a renumbered key disposes and recreates a live route).',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..requiredParameters.addAll([
            navParam('id', refer('int')),
            navParam('state', refer('ZfaRouteState')),
          ])
          ..initializers.addAll([
            const Code('id = id'),
            const Code('state = state'),
          ]),
      ),
    )
    ..fields.addAll([
      navField(
        'id',
        refer('int'),
        docs: ['/// The identity this entry keeps for its whole life.'],
      ),
      navField(
        'state',
        refer('ZfaRouteState'),
        docs: ['/// The route state this entry renders.'],
      ),
    ]),
);

/// The tab-shell members of [ZfaRouterDelegate]: the guarded tab switch and
/// the per-branch state resolution.
List<Method> tabShellMethods() => <Method>[
  navMethod(
    '_selectTabGuarded',
    returns: navType('Future', [refer('void')]),
    required: [
      navParam('destination', refer('ZfaDestination')),
      navParam('index', refer('int')),
      navParam('serial', refer('int')),
    ],
    async: true,
    body: const Code(
      'final tab = destination.tabs[index];\n'
      'final location = _tabPatterns[tab]!.expand(currentState.pathParameters);\n'
      'if (location == null) {\n'
      '  // A missing path parameter is never a literal `:name` segment in\n'
      '  // the location: keep the current valid location instead.\n'
      '  return;\n'
      '}\n'
      "final rawQuery = Uri.tryParse(currentState.location)?.query ?? '';\n"
      "final query = rawQuery.isEmpty ? '' : '?\$rawQuery';\n"
      'final previous = _stack.last;\n'
      'try {\n'
      "  final redirected = await _redirect(_resolve('\$location\$query').state);\n"
      '  if (_disposed ||\n'
      '      serial != _selectionSerial ||\n'
      '      !identical(_stack.last, previous)) {\n'
      '    return;\n'
      '  }\n'
      '  _currentTab = _tabIndexFor(redirected) ?? _currentTab;\n'
      '  _stack[_stack.length - 1] = _StackEntry(_stack.last.id, redirected);\n'
      '  _notify();\n'
      '} on Object catch (error, stackTrace) {\n'
      '  if (!_states.isClosed) {\n'
      '    _states.addError(error, stackTrace);\n'
      '  }\n'
      '}',
    ),
  ),
  navMethod(
    '_tabIndexFor',
    returns: navNullable(refer('int')),
    required: [navParam('state', refer('ZfaRouteState'))],
    body: const Code(
      'final destination = _destinationFor(state);\n'
      'if (destination == null || !destination.isTabShell) {\n'
      '  return null;\n'
      '}\n'
      'for (var index = 0; index < destination.tabs.length; index++) {\n'
      '  if (_tabPatterns[destination.tabs[index]]!.match(state.location) != null) {\n'
      '    return index;\n'
      '  }\n'
      '}\n'
      'return null;',
    ),
  ),
  navMethod(
    '_branchState',
    returns: refer('ZfaRouteState'),
    required: [
      navParam('owner', refer('ZfaRouteState')),
      navParam('tab', refer('ZfaTabDestination')),
    ],
    body: const Code(
      'final values = _tabPatterns[tab]!.match(owner.location);\n'
      'if (values != null) {\n'
      '  return _withMatch(owner.location, tab.path, values, from: owner);\n'
      '}\n'
      'final expanded = _tabPatterns[tab]!.expand(owner.pathParameters);\n'
      'if (expanded == null) {\n'
      '  // A missing path parameter is never a literal `:name` segment in\n'
      '  // the branch location: hand the builder the real shell state.\n'
      '  return owner;\n'
      '}\n'
      "final query = Uri.tryParse(owner.location)?.query ?? '';\n"
      'return _withMatch(\n'
      "  query.isEmpty ? expanded : '\$expanded?\$query',\n"
      '  tab.path,\n'
      '  owner.pathParameters,\n'
      '  from: owner,\n'
      ');',
    ),
  ),
];
