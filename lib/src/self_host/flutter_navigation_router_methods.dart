/// The ZfaRouterDelegate constructor and its two largest private method
/// builders, moved out of `flutter_navigation_router.dart` to keep that
/// module under the 500-line module-size ceiling (issue #1893 follow-up).
/// The emitted output is unchanged: the same code builders, now in a
/// sibling library the router imports.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The [ZfaRouterDelegate] constructor.
Constructor routerDelegateConstructor(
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
      const Code('this._buildLiteralMaps();'),
      const Code('final initial = _resolve(initialLocation ?? homePath);'),
      const Code('_stack.add(_StackEntry(_nextStackId++, initial.state));'),
      const Code('_currentTab = initial.tabIndex ?? 0;'),
      const Code('refreshListenable?.addListener(_replayDeepLinks);'),
    ])
    ..docs.addAll(['/// Creates the delegate.']),
);

/// The extracted `_selectTabGuarded` method, emitted as a private
/// extension member (issue #1865).
Method selectTabGuardedMethod() => navMethod(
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
    "  final redirected = await _redirect(_resolve('\$location\$query').state, context.withoutCancellation());\n"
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
    '  final shell = _shellOf(redirectedState);\n'
    '  if (shell != null) {\n'
    '    final existing = _stack.indexWhere((entry) => _shellOf(entry.state) == shell);\n'
    '    if (existing >= 0) {\n'
    '      _stack.removeRange(existing + 1, _stack.length);\n'
    '      _stack[existing] = _StackEntry(_stack[existing].id, redirectedState);\n'
    '      _notify();\n'
    '      return;\n'
    '    }\n'
    '  }\n'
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
Method branchStateMethod() => navMethod(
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
