/// The ZfaNavigationPort methods of the emitted router delegate.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The port half of [ZfaRouterDelegate]: named navigation over the stack,
/// guard redirects and the broadcast state stream.
List<Method> navigationPortMethods() {
  final result = navType('Result', [refer('void'), refer('AppFailure')]);
  final futureResult = navType('Future', [result]);
  final pathParameters = navType('Map', [refer('String'), refer('String')]);
  return <Method>[
    navMethod(
      'setNewRoutePath',
      returns: navType('Future', [refer('void')]),
      required: [navParam('configuration', refer('ZfaRouteState'))],
      override: true,
      async: true,
      body: const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        'final ready = isReady;\n'
        'if (ready != null && !ready()) {\n'
        '  _commit(_resolve(_deepLinks.park(configuration.location)));\n'
        '  return;\n'
        '}\n'
        'final generation = ++_navigationGeneration;\n'
        'try {\n'
        '  final redirected = await _redirect(configuration, context);\n'
        '  if (_disposed || generation != _navigationGeneration) {\n'
        '    return;\n'
        '  }\n'
        '  redirected.fold(\n'
        '    _commit,\n'
        '    (failure) {\n'
        '      if (!_states.isClosed) {\n'
        '        _states.addError(failure);\n'
        '      }\n'
        '    },\n'
        '  );\n'
        '} on ZfaContextAbortedException catch (aborted) {\n'
        '  if (!_states.isClosed) {\n'
        '    _states.addError(aborted.failure);\n'
        '  }\n'
        '}',
      ),
    ),
    navMethod(
      '_replayDeepLinks',
      returns: refer('void'),
      body: const Code(
        'if (_disposed) {\n'
        '  return;\n'
        '}\n'
        'final ready = isReady;\n'
        'if (ready != null && !ready()) {\n'
        '  return;\n'
        '}\n'
        'final next = _deepLinks.take();\n'
        'if (next == null) {\n'
        '  return;\n'
        '}\n'
        'unawaited(setNewRoutePath(_stateFor(next)));',
      ),
    ),
    for (final mode in const [
      (name: 'goNamed', call: '_NavigationMode.go'),
      (name: 'pushNamed', call: '_NavigationMode.push'),
      (name: 'replaceNamed', call: '_NavigationMode.replace'),
    ])
      navMethod(
        mode.name,
        returns: futureResult,
        required: [navParam('name', refer('String'))],
        named: [
          navNamedValue(
            'pathParameters',
            pathParameters,
            const Code('const <String, String>{}'),
          ),
          navNamedValue(
            'queryParameters',
            pathParameters,
            const Code('const <String, String>{}'),
          ),
          navNamed('context', refer('ZfaContext')),
        ],
        override: true,
        body: Code(
          'return _navigate(\n'
          '  context,\n'
          '  name,\n'
          '  pathParameters,\n'
          '  queryParameters,\n'
          '  ${mode.call},\n'
          ');',
        ),
      ),
    navMethod(
      'pop',
      returns: futureResult,
      required: [navParam('context', refer('ZfaContext'))],
      override: true,
      async: true,
      body: const Code(
        'if (_disposed) {\n'
        '  return _disposedFailure();\n'
        '}\n'
        'try {\n'
        '  context.throwIfCancelled();\n'
        '  final tab = _activeTabNavigator();\n'
        '  if (tab != null && tab.canPop()) {\n'
        '    tab.pop();\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  }\n'
        '  if (_stack.length > 1) {\n'
        '    _stack.removeLast();\n'
        '    _notify();\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  }\n'
        '  return Result<void, AppFailure>.err(\n'
        "    NotFoundFailure(message: 'the navigation stack is at its root'),\n"
        '  );\n'
        '} on ZfaContextAbortedException catch (aborted) {\n'
        '  return Result<void, AppFailure>.err(aborted.failure);\n'
        '} catch (error, stackTrace) {\n'
        '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
    ),
    navMethod(
      '_navigate',
      returns: futureResult,
      required: [
        navParam('context', refer('ZfaContext')),
        navParam('name', refer('String')),
        navParam('pathParameters', pathParameters),
        navParam('queryParameters', pathParameters),
        navParam('mode', refer('_NavigationMode')),
      ],
      async: true,
      body: const Code(
        'if (_disposed) {\n'
        '  return _disposedFailure();\n'
        '}\n'
        'try {\n'
        '  context.throwIfCancelled();\n'
        '  final generation = ++_navigationGeneration;\n'
        '  final match = _lookup(name);\n'
        '  if (match == null) {\n'
        '    return Result<void, AppFailure>.err(\n'
        "      NotFoundFailure(message: 'unknown route name: \$name'),\n"
        '    );\n'
        '  }\n'
        '  final location = match.pattern.expand(pathParameters);\n'
        '  if (location == null) {\n'
        '    return Result<void, AppFailure>.err(\n'
        "      NotFoundFailure(message: 'missing path parameter for route: \$name'),\n"
        '    );\n'
        '  }\n'
        '  final query = queryParameters.isEmpty\n'
        "      ? ''\n"
        "      : '?\${Uri(queryParameters: queryParameters).query}';\n"
        "  final redirected = await _redirect(_stateFor('\$location\$query'), context);\n"
        '  if (_disposed) {\n'
        '    return _disposedFailure();\n'
        '  }\n'
        '  if (generation != _navigationGeneration) {\n'
        '    return Result<void, AppFailure>.err(\n'
        "      AppFailure.cancelled(message: 'navigation was superseded'),\n"
        '    );\n'
        '  }\n'
        '  final redirectedState = redirected.valueOrNull;\n'
        '  if (redirectedState == null) {\n'
        '    return Result<void, AppFailure>.err(\n'
        '      redirected.errorOrNull ??\n'
        '          AppFailure.unexpected(\n'
        "            message: 'the redirect produced no route state',\n"
        '          ),\n'
        '    );\n'
        '  }\n'
        '  final shell = _shellOf(redirectedState);\n'
        '  if (shell != null) {\n'
        '    _currentTab = _tabIndexFor(redirectedState) ?? match.tabIndex ?? 0;\n'
        '    final existing = _stack.indexWhere((state) => _shellOf(state) == shell);\n'
        '    if (existing >= 0) {\n'
        '      // A tab shell is a singleton: its per-tab navigators and tab\n'
        '      // index live on the delegate, so a second live shell instance\n'
        '      // cannot be stacked. Bring the mounted shell to the front rather\n'
        '      // than mutating it behind the routes above it.\n'
        '      _stack.removeRange(existing + 1, _stack.length);\n'
        '      _stack[existing] = redirectedState;\n'
        '      _notify();\n'
        '      return Result<void, AppFailure>.ok(null);\n'
        '    }\n'
        '  }\n'
        '  switch (mode) {\n'
        '    case _NavigationMode.go:\n'
        '      _stack\n'
        '        ..clear()\n'
        '        ..add(redirectedState);\n'
        '    case _NavigationMode.push:\n'
        '      _stack.add(redirectedState);\n'
        '    case _NavigationMode.replace:\n'
        '      _stack[_stack.length - 1] = redirectedState;\n'
        '  }\n'
        '  _notify();\n'
        '  return Result<void, AppFailure>.ok(null);\n'
        '} on ZfaContextAbortedException catch (aborted) {\n'
        '  return Result<void, AppFailure>.err(aborted.failure);\n'
        '} catch (error, stackTrace) {\n'
        '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
    ),
    navMethod(
      'goNamedScoped',
      returns: futureResult,
      required: [navParam('name', refer('String'))],
      named: [
        navNamedValue('windowId', refer('String'), const Code("'main'")),
        navNamedValue('tabId', navNullable(refer('String'))),
        navNamedValue('profileId', navNullable(refer('String'))),
        navNamedValue(
          'pathParameters',
          pathParameters,
          const Code('const <String, String>{}'),
        ),
        navNamedValue(
          'queryParameters',
          pathParameters,
          const Code('const <String, String>{}'),
        ),
        navNamed('context', refer('ZfaContext')),
      ],
      override: true,
      body: const Code(
        'return goNamed(\n'
        '  name,\n'
        '  pathParameters: pathParameters,\n'
        '  queryParameters: queryParameters,\n'
        '  context: context,\n'
        ');',
      ),
    ),
    navMethod(
      'openDeepLink',
      returns: futureResult,
      required: [navParam('uri', refer('Uri'))],
      named: [navNamed('context', refer('ZfaContext'))],
      override: true,
      async: true,
      body: const Code(
        'if (_disposed) {\n'
        '  return _disposedFailure();\n'
        '}\n'
        'try {\n'
        '  context.throwIfCancelled();\n'
        '  final generation = ++_navigationGeneration;\n'
        '  final location = uri.toString();\n'
        '  if (_match(location) == null && notFoundPath == null) {\n'
        '    return Result<void, AppFailure>.err(\n'
        "      NotFoundFailure(message: 'no destination matches the deep link: \$location'),\n"
        '    );\n'
        '  }\n'
        '  final redirected = await _redirect(_resolve(location), context);\n'
        '  if (_disposed) {\n'
        '    return _disposedFailure();\n'
        '  }\n'
        '  if (generation != _navigationGeneration) {\n'
        '    return Result<void, AppFailure>.err(\n'
        "      AppFailure.cancelled(message: 'navigation was superseded'),\n"
        '    );\n'
        '  }\n'
        '  final redirectedState = redirected.valueOrNull;\n'
        '  if (redirectedState == null) {\n'
        '    return Result<void, AppFailure>.err(\n'
        '      redirected.errorOrNull ??\n'
        '          AppFailure.unexpected(\n'
        "            message: 'the redirect produced no route state',\n"
        '          ),\n'
        '    );\n'
        '  }\n'
        '  _commit(redirectedState.copyWith(\n'
        '    ingress: ZfaRouteIngress.deepLink,\n'
        '    sourceUri: location,\n'
        '  ));\n'
        '  return Result<void, AppFailure>.ok(null);\n'
        '} on ZfaContextAbortedException catch (aborted) {\n'
        '  return Result<void, AppFailure>.err(aborted.failure);\n'
        '} catch (error, stackTrace) {\n'
        '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
    ),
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
      body: Block.of([
        declareFinal('match')
            .assign(refer('_match').call([refer('location')]))
            .statement,
        refer('match')
            .nullSafeProperty('state')
            .ifNullThen(
              refer('_stateFor')
                  .call([refer('location')])
                  .property('copyWith')
                  .call([], {
                    'path': refer('_uriPath').call([
                      refer('Uri').property('parse').call([refer('location')]),
                    ]),
                    'matchedLocation': refer('_uriPath').call([
                      refer('Uri').property('parse').call([refer('location')]),
                    ]),
                  }),
            )
            .returned
            .statement,
      ]),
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
            .assign(refer('Uri').property('parse').call([refer('location')]))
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
