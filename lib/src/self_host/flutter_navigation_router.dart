/// The ZfaRouterDelegate emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_port.dart';
import 'flutter_navigation_port_support.dart';
import 'flutter_navigation_router_support.dart';
import 'flutter_navigation_router_methods.dart';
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
  selectTabGuardedMethod(),
  withMatchMethod(),
  branchStateMethod(),
  lookupMethod(),
  replayDeepLinksMethod(),
  _buildLiteralMapsMethod(),
  shellOfMethod(),
  destinationForMethod(),
];

/// The private extension carrying the delegate's largest private methods
/// (issue #1865): they exceed the 600-LOC per-file ceiling as one class, so
/// they move to a same-library private extension — privacy is library-wide,
/// so they keep access to the delegate's private state, and the public API is
/// unchanged (the members are private). The class body and the extension call
/// each other unqualified — both resolve inside the one library. This list is
/// the single source of truth: the class excludes exactly these names and the
/// extension emits exactly these methods.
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
      ..constructors.add(routerDelegateConstructor(navigatorKey, observers))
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
        Field((f) {
          f.name = '_literalFirstAny';
          f.type = navType('Map', [refer('String'), refer('ZfaDestination')]);
          f.late = true;
          f.modifier = FieldModifier.final$;
        }),
        Field((f) {
          f.name = '_literalFirstShell';
          f.type = navType('Map', [refer('String'), refer('ZfaDestination')]);
          f.late = true;
          f.modifier = FieldModifier.final$;
        }),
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
        navField(
          '_reportEpoch',
          refer('int'),
          assignment: const Code('0'),
          finalField: false,
          docs: [
            '/// Bumped on every notify, so [ZfaRouteInformationProvider] can',
            '/// tell a fresh state transition from a redundant re-report of the',
            '/// same route (issue #1969).',
          ],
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
          'reportEpoch',
          refer('int'),
          const Code('return _reportEpoch;'),
          docs: [
            '/// Bumped on every notify so the route-information provider can',
            '/// tell a transition from a redundant re-report (issue #1969).',
          ],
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
            '      // A removal during the build phase (persistentCallbacks)\n'
            '      // would notify listeners synchronously and risk notifying\n'
            '      // them while they build; defer the notify to the end of\n'
            '      // the frame. Outside the build phase it stays synchronous.\n'
            '      if (SchedulerBinding.instance.schedulerPhase ==\n'
            '          SchedulerPhase.persistentCallbacks) {\n'
            '        WidgetsBinding.instance.addPostFrameCallback((_) {\n'
            '          _notify();\n'
            '        });\n'
            '      } else {\n'
            '        _notify();\n'
            '      }\n'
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

/// The tab-shell members of [ZfaRouterDelegate]: the guarded tab switch and
/// the per-branch state resolution.
List<Method> tabShellMethods() => <Method>[
  selectTabGuardedMethod(),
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
  branchStateMethod(),
];

/// The literal-path fast maps, built once in the constructor. Moved to the
/// private extension (issue #1865) to keep the router part under the
/// 600-LOC ceiling; the ordered scan stays the exact fallback for
/// non-literal locations (issue #188).
Method _buildLiteralMapsMethod() => navMethod(
  '_buildLiteralMaps',
  returns: refer('void'),
  body: const Code(
    'final literalPaths = <String>{};\n'
    'for (final destination in _destinations) {\n'
    '  if (!destination.path.contains(":")) literalPaths.add(destination.path);\n'
    '  for (final tab in destination.tabs) {\n'
    '    if (!tab.path.contains(":")) literalPaths.add(tab.path);\n'
    '  }\n'
    '}\n'
    '_literalFirstAny = <String, ZfaDestination>{};\n'
    '_literalFirstShell = <String, ZfaDestination>{};\n'
    'for (final path in literalPaths) {\n'
    '  for (final destination in _destinations) {\n'
    '    final matches = _destinationPatterns[destination]!.match(path) != null ||\n'
    '        destination.tabs.any((t) => _tabPatterns[t]!.match(path) != null);\n'
    '    if (matches) _literalFirstAny.putIfAbsent(path, () => destination);\n'
    '    if (destination.isTabShell && matches) {\n'
    '      _literalFirstShell.putIfAbsent(path, () => destination);\n'
    '    }\n'
    '  }\n'
    '}',
  ),
);
