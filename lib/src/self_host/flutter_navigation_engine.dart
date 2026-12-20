/// The Navigator 2.0 engine value types emitted into zuraffa_flutter.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

part 'flutter_navigation_engine_destinations.dart';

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
