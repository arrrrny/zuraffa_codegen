/// The private resolution and bookkeeping helpers of the emitted router
/// delegate's navigation port.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The `_shellOf` helper: an O(1) literal-path fast path first, then the
/// unchanged linear scan — the exact optimization behind #188. Emitted into
/// the private `_ZfaRouterDelegateActions` extension (issue #1865) so the
/// router class part stays under the 600-LOC ceiling; the class calls it
/// unqualified inside the one library.
Method shellOfMethod() => navMethod(
  '_shellOf',
  returns: navNullable(refer('ZfaDestination')),
  required: [navParam('state', refer('ZfaRouteState'))],
  body: const Code(
    'final fast = _literalFirstShell[state.location];\n'
    'if (fast != null) {\n'
    '  return fast;\n'
    '}\n'
    'for (final destination in _destinations) {\n'
    '  if (!destination.isTabShell) {\n'
    '    continue;\n'
    '  }\n'
    '  if (_destinationPatterns[destination]!.match(state.location) != null) {\n'
    '    return destination;\n'
    '  }\n'
    '  for (final tab in destination.tabs) {\n'
    '    if (_tabPatterns[tab]!.match(state.location) != null) {\n'
    '      return destination;\n'
    '    }\n'
    '  }\n'
    '}\n'
    'return null;',
  ),
);

/// The `_destinationFor` helper: the O(1) literal-path fast path for any
/// destination, then the unchanged linear scan (#188). Emitted into the
/// private extension (issue #1865) like [shellOfMethod]; the class calls it
/// unqualified inside the one library.
Method destinationForMethod() => navMethod(
  '_destinationFor',
  returns: navNullable(refer('ZfaDestination')),
  required: [navParam('state', refer('ZfaRouteState'))],
  body: const Code(
    'final fast = _literalFirstAny[state.location];\n'
    'if (fast != null) {\n'
    '  return fast;\n'
    '}\n'
    'for (final destination in _destinations) {\n'
    '  if (_destinationPatterns[destination]!.match(state.location) != null) {\n'
    '    return destination;\n'
    '  }\n'
    '  for (final tab in destination.tabs) {\n'
    '    if (_tabPatterns[tab]!.match(state.location) != null) {\n'
    '      return destination;\n'
    '    }\n'
    '  }\n'
    '}\n'
    'return null;',
  ),
);

/// The helper half of `ZfaRouterDelegate`'s navigation port: matching,
/// resolution, redirects, stack commits, tab selection and notification.
List<Method> navigationPortSupportMethods() {
  final result = navType('Result', [refer('void'), refer('AppFailure')]);
  return <Method>[
    navMethod(
      '_disposedFailure',
      returns: result,
      body: const Code(
        'return Result<void, AppFailure>.err(\n'
        "  AppFailure.unexpected(message: 'the navigation port is disposed'),\n"
        ');',
      ),
    ),
    lookupMethod(),
    shellOfMethod(),
    destinationForMethod(),
    navMethod(
      '_activeTabNavigator',
      returns: navNullable(navType('NavigatorState')),
      body: const Code(
        'final destination = _destinationFor(currentState);\n'
        'if (destination == null || !destination.isTabShell) {\n'
        '  return null;\n'
        '}\n'
        'final index = _currentTab.clamp(0, destination.tabs.length - 1);\n'
        'return _tabKeys[destination.tabs[index].name]?.currentState;',
      ),
    ),
    navMethod(
      '_resolve',
      returns: refer('_ResolvedMatch'),
      required: [navParam('location', refer('String'))],
      body: const Code(
        'final match = _match(location);\n'
        'if (match != null) {\n'
        '  return match;\n'
        '}\n'
        'final state = _stateFor(location);\n'
        'if (state == null) {\n'
        '  return _ResolvedMatch(\n'
        "    ZfaRouteState(location: location, path: '', matchedLocation: ''),\n"
        '    null,\n'
        '    null,\n'
        '  );\n'
        '}\n'
        'return _ResolvedMatch(state, null, null);',
      ),
    ),
    redirectMethod(),
    navMethod(
      '_match',
      returns: navNullable(refer('_ResolvedMatch')),
      required: [navParam('location', refer('String'))],
      body: const Code(
        'for (final destination in _destinations) {\n'
        '  final values = _destinationPatterns[destination]!.match(location);\n'
        '  if (values != null) {\n'
        '    return _ResolvedMatch(\n'
        '      _withMatch(location, destination.path, values),\n'
        '      destination.redirect,\n'
        '      null,\n'
        '    );\n'
        '  }\n'
        '  for (var index = 0; index < destination.tabs.length; index++) {\n'
        '    final tab = destination.tabs[index];\n'
        '    final tabValues = _tabPatterns[tab]!.match(location);\n'
        '    if (tabValues != null) {\n'
        '      return _ResolvedMatch(\n'
        '        _withMatch(location, tab.path, tabValues),\n'
        '        tab.redirect ?? destination.redirect,\n'
        '        index,\n'
        '      );\n'
        '    }\n'
        '  }\n'
        '}\n'
        'return null;',
      ),
    ),
    withMatchMethod(),

    navMethod(
      '_commit',
      returns: refer('void'),
      required: [navParam('state', refer('ZfaRouteState'))],
      body: Block.of([
        const Code(
          '// A commit that changes nothing would still replace the entry\n'
          '// and notify, invalidating every pending guard await.\n'
          'if (state == _stack.last.state) {\n'
          '  return;\n'
          '}',
        ),
        refer('_currentTab')
            .assign(
              refer('_tabIndexFor')
                  .call([refer('state')])
                  .ifNullThen(refer('_currentTab')),
            )
            .statement,
        const Code(
          '_stack[_stack.length - 1] = _StackEntry(_stack.last.id, state);',
        ),
        refer('_notify').call([]).statement,
      ]),
    ),
    navMethod(
      '_selectTab',
      returns: refer('void'),
      required: [navParam('index', refer('int'))],
      body: const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        '// A later tap supersedes an earlier pending guard.\n'
        'final serial = ++_selectionSerial;\n'
        'final destination = _destinationFor(currentState);\n'
        'if (destination == null || !destination.isTabShell) {\n'
        '  return;\n'
        '}\n'
        'final clamped = index.clamp(0, destination.tabs.length - 1);\n'
        'if (clamped == _currentTab) {\n'
        '  return;\n'
        '}\n'
        'unawaited(_selectTabGuarded(destination, clamped, serial));',
      ),
    ),
    navMethod(
      '_notify',
      returns: refer('void'),
      body: const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        '_reportEpoch++;\n'
        'notifyListeners();\n'
        'if (!_states.isClosed) {\n'
        '  _states.add(currentState);\n'
        '}',
      ),
    ),
  ];
}

/// The extracted `_redirect` method, emitted as a private method
/// (issue #1865).
Method redirectMethod() => navMethod(
  '_redirect',
  returns: navType('Future', [
    navType('Result', [refer('ZfaRouteState'), refer('AppFailure')]),
  ]),
  required: [
    navParam('state', refer('ZfaRouteState')),
    navParam('callContext', refer('ZfaContext')),
  ],
  async: true,
  docs: [
    '/// Follows every redirect hop from [state], checking each',
    '/// destination\'s guard and reporting a cycle or the hop ceiling as',
    '/// a typed failure. [callContext] is the navigation call\'s own',
    '/// context, so its deadline and cancellation reach the guards.',
  ],
  body: const Code(
    'var current = state;\n'
    'final visited = <String>{state.location};\n'
    'var hops = 0;\n'
    'while (true) {\n'
    '  callContext.throwIfCancelled();\n'
    '  final match = _match(current.location);\n'
    '  if (match == null) {\n'
    '    final fallback = notFoundPath;\n'
    '    if (fallback == null || current.location == fallback) {\n'
    '      return Result<ZfaRouteState, AppFailure>.ok(current);\n'
    '    }\n'
    '    current = _resolve(fallback).state;\n'
    '    continue;\n'
    '  }\n'
    '  final redirect = match.redirect;\n'
    '  if (redirect == null) {\n'
    '    return Result<ZfaRouteState, AppFailure>.ok(match.state);\n'
    '  }\n'
    '  final next = await redirect(match.state, callContext);\n'
    '  callContext.throwIfCancelled();\n'
    '  if (next == null) {\n'
    '    return Result<ZfaRouteState, AppFailure>.ok(match.state);\n'
    '  }\n'
    '  if (hops >= ZfaRouterDelegate._maxRedirectHops) {\n'
    '    return Result<ZfaRouteState, AppFailure>.err(\n'
    '      AppFailure.unexpected(\n'
    "        message: 'redirect hop limit of \${ZfaRouterDelegate._maxRedirectHops} exceeded'\n"
    "            ' at \${current.location}',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  hops++;\n'
    '  if (!visited.add(next)) {\n'
    '    return Result<ZfaRouteState, AppFailure>.err(\n'
    '      AppFailure.unexpected(\n'
    "        message: 'redirect cycle detected at \$next',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  current = _resolve(next).state;\n'
    '}',
  ),
);

/// The extracted `_withMatch` method, emitted as a private method
/// (issue #1865).
Method withMatchMethod() {
  final pathParameters = navType('Map', [refer('String'), refer('String')]);
  return navMethod(
    '_withMatch',
    returns: refer('ZfaRouteState'),
    required: [
      navParam('location', refer('String')),
      navParam('path', refer('String')),
      navParam('values', pathParameters),
    ],
    named: [
      Parameter(
        (p) => p
          ..name = 'from'
          ..named = true
          ..type = navNullable(refer('ZfaRouteState')),
      ),
    ],
    body: Block.of([
      declareFinal('uri')
          .assign(
            refer('Uri')
                .property('tryParse')
                .call([refer('location')])
                .ifNullThen(refer('Uri').call([])),
          )
          .statement,
      refer('ZfaRouteState')
          .newInstance([], {
            'location': refer('location'),
            'path': refer('path'),
            'matchedLocation': refer('_uriPath').call([refer('uri')]),
            'pathParameters': refer('values'),
            'queryParameters': refer('uri').property('queryParameters'),
            'ingress': refer('from')
                .nullSafeProperty('ingress')
                .ifNullThen(refer('ZfaRouteIngress').property('navigation')),
            'sourceUri': refer('from').nullSafeProperty('sourceUri'),
          })
          .returned
          .statement,
    ]),
  );
}

/// The extracted `_lookup` method, emitted as a private method
/// (issue #1865).
Method lookupMethod() => navMethod(
  '_lookup',
  returns: navNullable(refer('_NamedMatch')),
  required: [navParam('name', refer('String'))],
  body: const Code(
    'for (final destination in _destinations) {\n'
    '  if (destination.name == name) {\n'
    '    return _NamedMatch(_destinationPatterns[destination]!, null);\n'
    '  }\n'
    '  for (var index = 0; index < destination.tabs.length; index++) {\n'
    '    final tab = destination.tabs[index];\n'
    '    if (tab.name == name) {\n'
    '      return _NamedMatch(_tabPatterns[tab]!, index);\n'
    '    }\n'
    '  }\n'
    '}\n'
    'return null;',
  ),
);
