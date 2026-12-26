/// The ZfaRouterDelegate emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_port.dart';
import 'flutter_navigation_port_support.dart';
import 'flutter_navigation_router_support.dart';
import 'flutter_navigation_support.dart';

/// The delegate and the small match types it returns.
List<Spec> flutterNavigationRouterBody() => <Spec>[
  _routerDelegateClass(),
  _routerDelegateActionsExtension(),
  ...navigationRouterSupportSpecs(),
];

/// The members moved into the private `_ZfaRouterDelegateActions`
/// extension — the single source of truth for both the extension's members
/// and the class body's exclusions. A rename or reorder here moves the
/// emitted extension and the port/shell exclusion together, instead of
/// leaving two hand-synced name lists behind.
List<Method> _routerDelegateMovedMethods() => <Method>[
  navigateMethod(),
  redirectMethod(),
  _selectTabGuardedMethod(),
  withMatchMethod(),
  _branchStateMethod(),
  lookupMethod(),
];

/// The private extension carrying the six largest `ZfaRouterDelegate`
/// methods (issue #1865): they exceed the 600-LOC per-file ceiling as one
/// class, so they move to a same-library private extension — privacy is
/// library-wide, so they keep access to the delegate's private state, and the
/// public API is unchanged (the members are private). The class body calls
/// them through `this.`; the extension calls them and the class's other
/// members unqualified (both resolve inside the extension).
Extension _routerDelegateActionsExtension() => Extension(
  (e) => e
    ..name = '_ZfaRouterDelegateActions'
    ..on = refer('ZfaRouterDelegate')
    ..methods.addAll(_routerDelegateMovedMethods()),
);

/// [ZfaRouterDelegate]'s port and tab-shell members with the six moved
/// into `_ZfaRouterDelegateActions` dropped. The moved names are derived
/// from [_routerDelegateMovedMethods] — the same list the extension emits —
/// so the exclusion cannot drift from the extension.
List<Method> _routerDelegatePortAndShellMethods() {
  final movedNames = _routerDelegateMovedMethods().map((m) => m.name).toSet();
  return <Method>[
    ...navigationPortMethods().where((m) => !movedNames.contains(m.name)),
    ...tabShellMethods().where((m) => !movedNames.contains(m.name)),
  ];
}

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
          '_navigationGeneration',
          refer('int'),
          assignment: const Code('0'),
          finalField: false,
          docs: [
            '/// The monotonic navigation counter: an async redirect that',
            '/// finishes after a newer navigation or disposal must not mutate',
            '/// the stack.',
          ],
        ),
        Field(
          (f) => f
            ..name = '_maxRedirectHops'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = const Code('8')
            ..docs.addAll([
              '/// The redirect hop ceiling: a chain longer than this is a',
              '/// routing configuration error, reported instead of followed',
              '/// forever.',
            ]),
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
        ..._routerDelegatePortAndShellMethods(),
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
            '      // Supersede an in-flight redirect: the navigator removed this\n'
            '      // page (system back), so a redirect that resolves later must\n'
            '      // not commit and undo the removal.\n'
            '      _navigationGeneration++;\n'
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
            '    for (final tab in destination.tabs) this._branchState(state, tab),\n'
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
            'super.dispose();\n'
            'await _states.close();',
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

/// The tab-shell members of [ZfaRouterDelegate]: the guarded tab switch and
/// the per-branch state resolution.
List<Method> tabShellMethods() => <Method>[
  _selectTabGuardedMethod(),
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
  _branchStateMethod(),
];

/// The extracted `_selectTabGuarded` method, emitted as a private
/// extension member (issue #1865).
Method _selectTabGuardedMethod() => navMethod(
  '_selectTabGuarded',
  returns: navType('Future', [refer('void')]),
  required: [
    navParam('destination', refer('ZfaDestination')),
    navParam('index', refer('int')),
    navParam('serial', refer('int')),
  ],
  async: true,
  body: const Code(
    'final generation = ++_navigationGeneration;\n'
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
    "  final redirected = await _redirect(_resolve('\$location\$query').state, context);\n"
    '  if (_disposed ||\n'
    '      generation != _navigationGeneration ||\n'
    '      serial != _selectionSerial ||\n'
    '      !identical(_stack.last, previous)) {\n'
    '    return;\n'
    '  }\n'
    '  final redirectedState = redirected.valueOrNull;\n'
    '  if (redirectedState == null) {\n'
    '    final failure = redirected.errorOrNull;\n'
    '    if (failure != null && !_states.isClosed) {\n'
    '      _states.addError(failure);\n'
    '    }\n'
    '    return;\n'
    '  }\n'
    '  _currentTab = _tabIndexFor(redirectedState) ?? _currentTab;\n'
    '  _stack[_stack.length - 1] = _StackEntry(_stack.last.id, redirectedState);\n'
    '  _notify();\n'
    '} on Object catch (error, stackTrace) {\n'
    '  if (!_states.isClosed) {\n'
    '    _states.addError(error, stackTrace);\n'
    '  }\n'
    '}',
  ),
);

/// The extracted `_branchState` method, emitted as a private
/// extension member (issue #1865).
Method _branchStateMethod() => navMethod(
  '_branchState',
  returns: refer('ZfaRouteState'),
  required: [
    navParam('owner', refer('ZfaRouteState')),
    navParam('tab', refer('ZfaTabDestination')),
  ],
  body: const Code(
    'final pattern = _tabPatterns[tab]!;\n'
    'final values = pattern.match(owner.location);\n'
    'if (values != null) {\n'
    '  return _withMatch(owner.location, tab.path, values, from: owner);\n'
    '}\n'
    'final own = pattern.select(owner.pathParameters);\n'
    'final expanded = pattern.expand(own);\n'
    'if (expanded == null) {\n'
    '  // A missing path parameter is never a literal `:name` segment in\n'
    '  // the branch location, and a branch never inherits another\n'
    "  // route's parameters: keep the shell location with the branch's\n"
    '  // own known values only.\n'
    '  return _withMatch(owner.location, owner.path, own, from: owner);\n'
    '}\n'
    "final query = Uri.tryParse(owner.location)?.query ?? '';\n"
    'return _withMatch(\n'
    "  query.isEmpty ? expanded : '\$expanded?\$query',\n"
    '  tab.path,\n'
    '  own,\n'
    '  from: owner,\n'
    ');',
  ),
);
