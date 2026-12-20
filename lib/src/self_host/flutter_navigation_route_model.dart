/// The route-pattern and destination value types of the navigation engine
/// (part of `flutter_navigation_engine.dart`).
part of 'flutter_navigation_engine.dart';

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
