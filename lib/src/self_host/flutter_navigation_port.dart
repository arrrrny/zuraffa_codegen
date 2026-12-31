/// The ZfaNavigationPort methods of the emitted router delegate.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_port_support.dart';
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
        'final generation = ++_navigationGeneration;\n'
        'final ready = isReady;\n'
        'if (ready != null && !ready()) {\n'
        '  _commit(_resolve(_deepLinks.park(configuration)).state);\n'
        '  return;\n'
        '}\n'
        'try {\n'
        '  final callContext = context.withoutCancellation();\n'
        '  final redirected = await _redirect(configuration, callContext);\n'
        '  if (_disposed || generation != _navigationGeneration) {\n'
        '    return;\n'
        '  }\n'
        '  redirected.fold(\n'
        '    (state) => _commit(state.copyWith(\n'
        '      ingress: configuration.ingress,\n'
        '      sourceUri: configuration.sourceUri,\n'
        '    )),\n'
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
        '    _navigationGeneration++;\n'
        '    tab.pop();\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  }\n'
        '  if (_stack.length > 1) {\n'
        '    _navigationGeneration++;\n'
        '    _stack.removeLast();\n'
        '    _currentTab = _tabIndexFor(currentState) ?? _currentTab;\n'
        '    _notify();\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  }\n'
        '  return Result<void, AppFailure>.err(\n'
        "    NotFoundFailure(message: 'the navigation stack is at its root'),\n"
        '  );\n'
        '} on ZfaContextAbortedException catch (aborted) {\n'
        '  return Result<void, AppFailure>.err(aborted.failure);\n'
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
    ),
    navigateMethod(),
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
        "if (windowId != 'main' || tabId != null || profileId != null) {\n"
        '  return Future<Result<void, AppFailure>>.value(\n'
        '    Result<void, AppFailure>.err(\n'
        '      AppFailure.policyDenied(\n'
        '        message:\n'
        "            'single-window ZfaRouterDelegate cannot scope navigation to '\n"
        "            'windowId=\$windowId, tabId=\$tabId, profileId=\$profileId',\n"
        '      ),\n'
        '    ),\n'
        '  );\n'
        '}\n'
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
        '  final ready = isReady;\n'
        '  if (ready != null && !ready()) {\n'
        '    final parked = _resolve(location).state.copyWith(\n'
        '      ingress: ZfaRouteIngress.deepLink,\n'
        '      sourceUri: location,\n'
        '    );\n'
        '    _commit(_resolve(_deepLinks.park(parked)).state);\n'
        '    return Result<void, AppFailure>.ok(null);\n'
        '  }\n'
        '  final redirected = await _redirect(_resolve(location).state, context);\n'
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
        '} on Object catch (error, stackTrace) {\n'
        '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
        '}',
      ),
    ),
    ...navigationPortSupportMethods(),
  ];
}

/// The extracted `_replayDeepLinks` method, emitted as a private member of
/// the private `_ZfaRouterDelegateActions` extension (issue #2108): lifting it
/// out of the class part frees the ~26 lines the 600-LOC facade ceiling needs
/// for the `setNewRoutePath` context fix. Privacy is library-wide, so the
/// class body's unqualified calls still resolve through the extension.
Method replayDeepLinksMethod() => navMethod(
  '_replayDeepLinks',
  returns: navType('Future', [refer('void')]),
  async: true,
  body: const Code(
    'if (_disposed) {\n'
    '  return;\n'
    '}\n'
    'if (_replaying) {\n'
    '  return;\n'
    '}\n'
    '_replaying = true;\n'
    'try {\n'
    '  while (!_disposed) {\n'
    '    final ready = isReady;\n'
    '    if (ready != null && !ready()) {\n'
    '      return;\n'
    '    }\n'
    '    final next = _deepLinks.take();\n'
    '    if (next == null) {\n'
    '      return;\n'
    '    }\n'
    '    await setNewRoutePath(next);\n'
    '  }\n'
    '} finally {\n'
    '  _replaying = false;\n'
    '}',
  ),
);

/// The extracted `_navigate` method, emitted as a private method
/// (issue #1865).
Method navigateMethod() {
  final futureResult = navType('Future', [
    navType('Result', [refer('void'), refer('AppFailure')]),
  ]);
  final pathParameters = navType('Map', [refer('String'), refer('String')]);
  return navMethod(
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
      "  final state = _stateFor('\$location\$query');\n"
      '  if (state == null) {\n'
      '    return Result<void, AppFailure>.err(\n'
      "      AppFailure.unexpected(message: 'malformed route location: \$location'),\n"
      '    );\n'
      '  }\n'
      '  final redirected = await _redirect(state, context);\n'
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
      '    final existing = _stack.indexWhere((entry) => _shellOf(entry.state) == shell);\n'
      '    if (existing >= 0) {\n'
      '      // A tab shell is a singleton: its per-tab navigators and tab\n'
      '      // index live on the delegate, so a second live shell instance\n'
      '      // cannot be stacked. Bring the mounted shell to the front,\n'
      '      // discarding the routes above it: a tab route has no push\n'
      '      // semantics over a shell, and the shell cannot stay mounted\n'
      '      // below a route that navigated into one of its tabs.\n'
      '      _stack.removeRange(existing + 1, _stack.length);\n'
      '      _stack[existing] = _StackEntry(_stack[existing].id, redirectedState);\n'
      '      _notify();\n'
      '      return Result<void, AppFailure>.ok(null);\n'
      '    }\n'
      '  }\n'
      '  switch (mode) {\n'
      '    case _NavigationMode.go:\n'
      '      _stack\n'
      '        ..clear()\n'
      '        ..add(_StackEntry(_nextStackId++, redirectedState));\n'
      '    case _NavigationMode.push:\n'
      '      _stack.add(_StackEntry(_nextStackId++, redirectedState));\n'
      '    case _NavigationMode.replace:\n'
      '      _stack[_stack.length - 1] = _StackEntry(_stack.last.id, redirectedState);\n'
      '  }\n'
      '  _notify();\n'
      '  return Result<void, AppFailure>.ok(null);\n'
      '} on ZfaContextAbortedException catch (aborted) {\n'
      '  return Result<void, AppFailure>.err(aborted.failure);\n'
      '} on Object catch (error, stackTrace) {\n'
      '  return Result<void, AppFailure>.err(AppFailure.from(error, stackTrace));\n'
      '}',
    ),
  );
}
