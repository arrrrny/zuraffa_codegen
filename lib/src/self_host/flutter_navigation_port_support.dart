/// The private resolution and bookkeeping helpers of the emitted router
/// delegate's navigation port.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The helper half of `ZfaRouterDelegate`'s navigation port: matching,
/// resolution, redirects, stack commits, tab selection and notification.
List<Method> navigationPortSupportMethods() {
  final result = navType('Result', [refer('void'), refer('AppFailure')]);
  final pathParameters = navType('Map', [refer('String'), refer('String')]);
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
    navMethod(
      '_lookup',
      returns: navNullable(refer('_NamedMatch')),
      required: [navParam('name', refer('String'))],
      body: const Code(
        'for (final destination in _destinations) {\n'
        '  if (destination.name == name) {\n'
        '    return _NamedMatch(ZfaRoutePattern(destination.path), null);\n'
        '  }\n'
        '  for (var index = 0; index < destination.tabs.length; index++) {\n'
        '    if (destination.tabs[index].name == name) {\n'
        '      return _NamedMatch(\n'
        '        ZfaRoutePattern(destination.tabs[index].path),\n'
        '        index,\n'
        '      );\n'
        '    }\n'
        '  }\n'
        '}\n'
        'return null;',
      ),
    ),
    navMethod(
      '_shellOf',
      returns: navNullable(refer('ZfaDestination')),
      required: [navParam('state', refer('ZfaRouteState'))],
      body: const Code(
        'for (final destination in _destinations) {\n'
        '  if (!destination.isTabShell) {\n'
        '    continue;\n'
        '  }\n'
        '  if (ZfaRoutePattern(destination.path).match(state.location) != null) {\n'
        '    return destination;\n'
        '  }\n'
        '  for (final tab in destination.tabs) {\n'
        '    if (ZfaRoutePattern(tab.path).match(state.location) != null) {\n'
        '      return destination;\n'
        '    }\n'
        '  }\n'
        '}\n'
        'return null;',
      ),
    ),
    navMethod(
      '_destinationFor',
      returns: navNullable(refer('ZfaDestination')),
      required: [navParam('state', refer('ZfaRouteState'))],
      body: const Code(
        'for (final destination in _destinations) {\n'
        '  if (ZfaRoutePattern(destination.path).match(state.location) != null) {\n'
        '    return destination;\n'
        '  }\n'
        '  for (final tab in destination.tabs) {\n'
        '    if (ZfaRoutePattern(tab.path).match(state.location) != null) {\n'
        '      return destination;\n'
        '    }\n'
        '  }\n'
        '}\n'
        'return null;',
      ),
    ),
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
      returns: refer('ZfaRouteState'),
      required: [navParam('location', refer('String'))],
      body: const Code(
        'final match = _match(location);\n'
        'if (match != null) {\n'
        '  return match.state;\n'
        '}\n'
        'final state = _stateFor(location);\n'
        'if (state == null) {\n'
        "  return ZfaRouteState(location: location, path: '', matchedLocation: '');\n"
        '}\n'
        'return state;',
      ),
    ),
    navMethod(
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
        '    return Result<ZfaRouteState, AppFailure>.ok(_resolve(fallback));\n'
        '  }\n'
        '  final redirect = match.redirect;\n'
        '  if (redirect == null) {\n'
        '    return Result<ZfaRouteState, AppFailure>.ok(match.state);\n'
        '  }\n'
        '  if (hops >= _maxRedirectHops) {\n'
        '    return Result<ZfaRouteState, AppFailure>.err(\n'
        '      AppFailure.unexpected(\n'
        "        message: 'redirect hop limit of \$_maxRedirectHops exceeded'\n"
        "            ' at \${current.location}',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  hops++;\n'
        '  final next = await redirect(match.state, callContext);\n'
        '  callContext.throwIfCancelled();\n'
        '  if (next == null) {\n'
        '    return Result<ZfaRouteState, AppFailure>.ok(match.state);\n'
        '  }\n'
        '  if (!visited.add(next)) {\n'
        '    return Result<ZfaRouteState, AppFailure>.err(\n'
        '      AppFailure.unexpected(\n'
        "        message: 'redirect cycle detected at \$next',\n"
        '      ),\n'
        '    );\n'
        '  }\n'
        '  current = _resolve(next);\n'
        '}',
      ),
    ),
    navMethod(
      '_match',
      returns: navNullable(refer('_ResolvedMatch')),
      required: [navParam('location', refer('String'))],
      body: const Code(
        'for (final destination in _destinations) {\n'
        '  final values = ZfaRoutePattern(destination.path).match(location);\n'
        '  if (values != null) {\n'
        '    return _ResolvedMatch(\n'
        '      _withMatch(location, destination.path, values),\n'
        '      destination.redirect,\n'
        '    );\n'
        '  }\n'
        '  for (var index = 0; index < destination.tabs.length; index++) {\n'
        '    final tab = destination.tabs[index];\n'
        '    final tabValues = ZfaRoutePattern(tab.path).match(location);\n'
        '    if (tabValues != null) {\n'
        '      _currentTab = index;\n'
        '      return _ResolvedMatch(\n'
        '        _withMatch(location, tab.path, tabValues),\n'
        '        tab.redirect ?? destination.redirect,\n'
        '      );\n'
        '    }\n'
        '  }\n'
        '}\n'
        'return null;',
      ),
    ),
    navMethod(
      '_withMatch',
      returns: refer('ZfaRouteState'),
      required: [
        navParam('location', refer('String')),
        navParam('path', refer('String')),
        navParam('values', pathParameters),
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
            })
            .returned
            .statement,
      ]),
    ),
    navMethod(
      '_commit',
      returns: refer('void'),
      required: [navParam('state', refer('ZfaRouteState'))],
      body: Block.of([
        refer('_stack')
            .index(
              refer('_stack').property('length').operatorSubtract(literal(1)),
            )
            .assign(refer('state'))
            .statement,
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
        'final destination = _destinationFor(currentState);\n'
        'if (destination == null || !destination.isTabShell) {\n'
        '  return;\n'
        '}\n'
        'final clamped = index.clamp(0, destination.tabs.length - 1);\n'
        'if (clamped == _currentTab) {\n'
        '  return;\n'
        '}\n'
        'unawaited(_selectTabGuarded(destination, clamped));',
      ),
    ),
    navMethod(
      '_notify',
      returns: refer('void'),
      body: const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        'notifyListeners();\n'
        'if (!_states.isClosed) {\n'
        '  _states.add(currentState);\n'
        '}',
      ),
    ),
  ];
}
