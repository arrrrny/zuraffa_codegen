/// The Navigator 2.0 engine value types emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The engine's value types: the route pattern, the destination table, the
/// deep-link buffer, the route-information parser and the page.
List<Spec> flutterNavigationEngineBody() => <Spec>[
  _stateForFunction(),
  _uriPathFunction(),
  _uriSegmentsFunction(),
  _routePatternClass(),
  _destinationClass(),
  _tabDestinationClass(),
  _deepLinkBufferClass(),
  _routeInformationParserClass(),
  _pageClass(),
];

Method _stateForFunction() => Method(
  (m) => m
    ..name = '_stateFor'
    ..returns = navNullable(refer('ZfaRouteState'))
    ..requiredParameters.add(navParam('location', refer('String')))
    ..body = Block.of([
      declareFinal('uri')
          .assign(refer('Uri').property('tryParse').call([refer('location')]))
          .statement,
      const Code('if (uri == null) {\n  return null;\n}'),
      refer('ZfaRouteState')
          .newInstance([], {
            'location': refer('location'),
            'path': refer('_uriPath').call([refer('uri')]),
            'matchedLocation': refer('_uriPath').call([refer('uri')]),
            'queryParameters': refer('uri').property('queryParameters'),
          })
          .returned
          .statement,
    ]),
);

/// `_uriPath`.
Method _uriPathFunction() => Method(
  (m) => m
    ..name = '_uriPath'
    ..returns = refer('String')
    ..requiredParameters.add(navParam('uri', refer('Uri')))
    ..docs.addAll([
      '/// The route path of [uri]: its path, with a custom-scheme authority',
      '/// folded in.',
      '///',
      '/// `zikzak://product/123` parses `product` as the host, but a custom',
      '/// scheme names the app, not a server: its route is `/product/123`,',
      '/// the shape `zik_zak_v8`\'s route table matches. An `http(s)` host is',
      '/// a real server and stays out of the path.',
    ])
    ..body = const Code(
      'final host = uri.host;\n'
      "if (host.isEmpty || uri.scheme == 'http' || uri.scheme == 'https') {\n"
      '  return uri.path;\n'
      '}\n'
      "return '/\$host\${uri.path}';\n",
    ),
);

/// `_uriSegments`.
Method _uriSegmentsFunction() => Method(
  (m) => m
    ..name = '_uriSegments'
    ..returns = navType('List', [refer('String')])
    ..requiredParameters.add(navParam('uri', refer('Uri')))
    ..docs.addAll([
      '/// The path segments of [uri], with a custom-scheme authority folded',
      '/// in: the segment-shape counterpart of [_uriPath].',
    ])
    ..body = const Code(
      'final host = uri.host;\n'
      "if (host.isEmpty || uri.scheme == 'http' || uri.scheme == 'https') {\n"
      '  return uri.pathSegments;\n'
      '}\n'
      'return <String>[host, ...uri.pathSegments];\n',
    ),
);

/// `ZfaRoutePattern`.
Class _routePatternClass() => Class(
  (b) => b
    ..name = 'ZfaRoutePattern'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// Matches and expands a route path pattern such as `/products/:id`.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..requiredParameters.add(navParam('path', refer('String')))
          ..initializers.addAll([
            const Code('path = path'),
            const Code(
              "_segments = path.split('/')"
              '.where((segment) => segment.isNotEmpty)'
              '.toList(growable: false)',
            ),
          ]),
      ),
    )
    ..fields.addAll([
      navField(
        'path',
        refer('String'),
        docs: ['/// The declared pattern, e.g. `/products/:id`.'],
      ),
      navField('_segments', navType('List', [refer('String')])),
    ])
    ..methods.addAll([
      navMethod(
        'match',
        returns: navNullable(
          navType('Map', [refer('String'), refer('String')]),
        ),
        required: [navParam('location', refer('String'))],
        docs: [
          '/// The parameter values [location] matches, or `null` when it does',
          '/// not match. Matching is exact on the path segments: a registered',
          '/// destination is one location, never a prefix of a deeper one.',
          '///',
          '/// A custom-scheme authority is folded into the segments',
          '/// (`zikzak://product/42` matches `/product/:id`); an `http(s)` host',
          '/// is a server and is not part of the route.',
        ],
        body: const Code(
          'final uri = Uri.tryParse(location);\n'
          'if (uri == null) {\n'
          '  return null;\n'
          '}\n'
          'final actual = _uriSegments(uri);\n'
          'if (actual.length != _segments.length) {\n'
          '  return null;\n'
          '}\n'
          'final values = <String, String>{};\n'
          'for (var index = 0; index < _segments.length; index++) {\n'
          '  final expected = _segments[index];\n'
          "  if (expected.startsWith(':')) {\n"
          '    values[expected.substring(1)] = actual[index];\n'
          '  } else if (expected != actual[index]) {\n'
          '    return null;\n'
          '  }\n'
          '}\n'
          'return values;',
        ),
      ),
      navMethod(
        'expand',
        returns: navNullable(refer('String')),
        required: [
          navParam(
            'parameters',
            navType('Map', [refer('String'), refer('String')]),
          ),
        ],
        docs: [
          '/// This pattern with every `:name` segment replaced from',
          '/// [parameters], or `null` when a parameter is missing.',
          '///',
          '/// A missing parameter is a typed failure, never a literal',
          '/// `:name` segment the view would then consume as an id.',
        ],
        body: const Code(
          'final parts = <String>[];\n'
          'for (final segment in _segments) {\n'
          "  if (!segment.startsWith(':')) {\n"
          '    parts.add(segment);\n'
          '    continue;\n'
          '  }\n'
          '  final value = parameters[segment.substring(1)];\n'
          '  if (value == null) {\n'
          '    return null;\n'
          '  }\n'
          '  parts.add(Uri.encodeComponent(value));\n'
          '}\n'
          "return '/\${parts.join('/')}';",
        ),
      ),
      navMethod(
        'select',
        returns: navType('Map', [refer('String'), refer('String')]),
        required: [
          navParam(
            'values',
            navType('Map', [refer('String'), refer('String')]),
          ),
        ],
        docs: [
          '/// The entries of [values] named by this pattern.',
          '///',
          '/// A branch reads only the parameters its own pattern declares:',
          "/// another route's values never leak into its builder.",
        ],
        body: const Code(
          'final own = <String, String>{};\n'
          'for (final segment in _segments) {\n'
          "  if (!segment.startsWith(':')) {\n"
          '    continue;\n'
          '  }\n'
          '  final name = segment.substring(1);\n'
          '  final value = values[name];\n'
          '  if (value != null) {\n'
          '    own[name] = value;\n'
          '  }\n'
          '}\n'
          'return own;',
        ),
      ),
    ]),
);

/// `ZfaDestination`.
Class _destinationClass() {
  final tabs = navType('List', [refer('ZfaTabDestination')]);
  return Class(
    (b) => b
      ..name = 'ZfaDestination'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// One named destination [ZfaRouterDelegate] can build.',
        '///',
        '/// A destination carries either a [builder] (a plain route) or',
        '/// [tabs] (a tab shell). [redirect] is the generated guard/deep-link',
        '/// check: it returns a location to redirect to, or `null` to stay.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              navNamedToThis('name'),
              navNamedToThis('path'),
              navNamedToThis('builder', required: false),
              navNamedToThis('redirect', required: false),
              navNamedDefault(
                'tabs',
                tabs,
                const Code('const <ZfaTabDestination>[]'),
              ),
              navNamedToThis('tabShellBuilder', required: false),
            ])
            ..initializers.add(
              const Code(
                "assert(builder != null || tabs.length > 0, 'a destination "
                "needs a builder or tabs')",
              ),
            ),
        ),
      )
      ..fields.addAll([
        navField(
          'name',
          refer('String'),
          docs: ['/// The route name, e.g. `productDetailView`.'],
        ),
        navField(
          'path',
          refer('String'),
          docs: ['/// The path pattern, e.g. `/products/:id`.'],
        ),
        navField(
          'builder',
          navNullable(
            navFunction(navFlutter('Widget'), [refer('ZfaRouteState')]),
          ),
          docs: ['/// Builds the view for a plain route.'],
        ),
        navField(
          'redirect',
          navNullable(
            navFunction(navType('Future', [navNullable(refer('String'))]), [
              refer('ZfaRouteState'),
              refer('ZfaContext'),
            ]),
          ),
          docs: ['/// The guard/deep-link redirect for this route family.'],
        ),
        navField('tabs', tabs, docs: ['/// The tab routes a shell hosts.']),
        navField(
          'tabShellBuilder',
          navNullable(
            navFunction(navFlutter('Widget'), [refer('ZfaTabShellNavigator')]),
          ),
          docs: [
            '/// Wraps the mounted shell (the app\'s `<View>TabShell` seam).',
          ],
        ),
      ])
      ..methods.add(
        navGetter(
          'isTabShell',
          refer('bool'),
          const Code('return tabs.isNotEmpty;'),
          docs: ['/// Whether this destination is a tab shell.'],
        ),
      ),
  );
}

/// `ZfaTabDestination`.
Class _tabDestinationClass() => Class(
  (b) => b
    ..name = 'ZfaTabDestination'
    ..modifier = ClassModifier.final$
    ..docs.addAll(['/// One tab of a [ZfaDestination] that hosts a tab shell.'])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..optionalParameters.addAll([
            navNamedToThis('name'),
            navNamedToThis('path'),
            navNamedToThis('builder'),
            navNamedToThis('redirect', required: false),
          ]),
      ),
    )
    ..fields.addAll([
      navField(
        'name',
        refer('String'),
        docs: ['/// The route name, e.g. `profileView`.'],
      ),
      navField(
        'path',
        refer('String'),
        docs: ['/// The path pattern, e.g. `/settings/profile`.'],
      ),
      navField(
        'builder',
        navFunction(navFlutter('Widget'), [refer('ZfaRouteState')]),
        docs: ['/// Builds the tab\'s view.'],
      ),
      navField(
        'redirect',
        navNullable(
          navFunction(navType('Future', [navNullable(refer('String'))]), [
            refer('ZfaRouteState'),
            refer('ZfaContext'),
          ]),
        ),
        docs: ['/// The guard/deep-link redirect for this tab.'],
      ),
    ]),
);

/// `ZfaDeepLinkBuffer`.
Class _deepLinkBufferClass() => Class(
  (b) => b
    ..name = 'ZfaDeepLinkBuffer'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// FIFO of route states parked before the application is ready.',
      '///',
      '/// The delegate parks every non-home state while `isReady()` is',
      '/// false and drains the whole FIFO on every readiness notification',
      '/// afterwards, so a cold start onto a nested route is not dropped by',
      '/// a router whose composition is not mounted yet.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..optionalParameters.add(navNamedToThis('homePath'))
          ..docs.addAll([
            '/// Creates a buffer that treats [homePath] as the location to',
            '/// show while links are parked.',
          ]),
      ),
    )
    ..fields.addAll([
      navField(
        'homePath',
        refer('String'),
        docs: ['/// The location shown while a link is parked.'],
      ),
      navField(
        '_pending',
        navType('List', [refer('ZfaRouteState')]),
        assignment: const Code('<ZfaRouteState>[]'),
      ),
    ])
    ..methods.addAll([
      navGetter(
        'pending',
        navType('List', [refer('ZfaRouteState')]),
        const Code('return List<ZfaRouteState>.unmodifiable(_pending);'),
        docs: ['/// The parked states, oldest first.'],
      ),
      navGetter(
        'hasPending',
        refer('bool'),
        const Code('return _pending.isNotEmpty;'),
        docs: ['/// Whether a link is waiting.'],
      ),
      navMethod(
        'park',
        returns: refer('String'),
        required: [navParam('state', refer('ZfaRouteState'))],
        body: const Code(
          'if (state.location != homePath) {\n'
          '  _pending.add(state);\n'
          '}\n'
          'return homePath;',
        ),
        docs: [
          '/// Parks [state] (unless it is [homePath]) and answers the',
          '/// location to show instead.',
        ],
      ),
      navMethod(
        'take',
        returns: navNullable(refer('ZfaRouteState')),
        body: const Code(
          'if (_pending.isEmpty) {\n'
          '  return null;\n'
          '}\n'
          'return _pending.removeAt(0);',
        ),
        docs: [
          '/// Removes and returns the oldest parked state, or `null` when',
          '/// none is waiting.',
        ],
      ),
    ]),
);

/// `ZfaRouteInformationParser`.
Class _routeInformationParserClass() => Class(
  (b) => b
    ..name = 'ZfaRouteInformationParser'
    ..modifier = ClassModifier.final$
    ..extend = navType('RouteInformationParser', [refer('ZfaRouteState')])
    ..docs.addAll([
      '/// Parses OS route information into the kernel\'s wire-safe',
      '/// [ZfaRouteState].',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..docs.addAll(['/// Creates the parser.']),
      ),
    )
    ..methods.addAll([
      navMethod(
        'parseRouteInformation',
        returns: navType('Future', [refer('ZfaRouteState')]),
        required: [navParam('routeInformation', navType('RouteInformation'))],
        override: true,
        async: true,
        body: const Code(
          'return _stateFor(routeInformation.uri.toString()) ??\n'
          "    const ZfaRouteState(location: '/', path: '/', matchedLocation: '/');",
        ),
      ),
      navMethod(
        'restoreRouteInformation',
        returns: navType('RouteInformation'),
        required: [navParam('configuration', refer('ZfaRouteState'))],
        override: true,
        body: const Code(
          'return RouteInformation(\n'
          '  uri: Uri.tryParse(configuration.location) ?? Uri(),\n'
          ');',
        ),
      ),
    ]),
);

/// `ZfaPage<T>`.
Class _pageClass() => Class(
  (b) => b
    ..name = 'ZfaPage'
    ..modifier = ClassModifier.final$
    ..types.add(refer('T'))
    ..extend = navType('Page', [refer('T')])
    ..docs.addAll([
      '/// A [Page] over a plain child widget, so the navigator stays on',
      '/// `package:flutter/widgets.dart` (no `material` / `cupertino` page',
      '/// required).',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..optionalParameters.addAll([navKey(), navNamedToThis('child')])
          ..docs.addAll(['/// Creates a page showing [child].']),
      ),
    )
    ..fields.add(
      navField('child', navFlutter('Widget'), docs: ['/// The widget shown.']),
    )
    ..methods.add(
      navMethod(
        'createRoute',
        returns: navType('Route', [refer('T')]),
        required: [navParam('context', navFlutter('BuildContext'))],
        override: true,
        body: const Code(
          'late final PageRouteBuilder<T> route;\n'
          'route = PageRouteBuilder<T>(\n'
          '  settings: this,\n'
          '  // Read the CURRENT page off the route: the navigator updates a\n'
          '  // page route\'s settings in place when the delegate rebuilds, and\n'
          '  // a closure over the constructor\'s child would freeze the first\n'
          '  // build.\n'
          '  pageBuilder: (context, animation, secondaryAnimation) =>\n'
          '      (route.settings as ZfaPage<T>).child,\n'
          ');\n'
          'return route;',
        ),
      ),
    ),
);

/// `ZfaRouterDelegate`.
