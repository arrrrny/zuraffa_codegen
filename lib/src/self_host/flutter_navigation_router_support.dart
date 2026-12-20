/// The match types the emitted router delegate returns.
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_support.dart';

/// The enum and value types the delegate's matching returns: the navigation
/// mode, a named match, a resolved match and a stack entry.
List<Spec> navigationRouterSupportSpecs() => <Spec>[
  _navigationModeEnum(),
  _namedMatchClass(),
  _resolvedMatchClass(),
  _stackEntryClass(),
];

/// `_NavigationMode`.

Enum _navigationModeEnum() => Enum(
  (b) => b
    ..name = '_NavigationMode'
    ..docs.addAll([
      '/// The navigation modes a [ZfaNavigationPort] call maps to.',
    ])
    ..values.addAll([
      EnumValue((v) => v..name = 'go'),
      EnumValue((v) => v..name = 'push'),
      EnumValue((v) => v..name = 'replace'),
    ]),
);

/// `_NamedMatch`.
Class _namedMatchClass() => Class(
  (b) => b
    ..name = '_NamedMatch'
    ..modifier = ClassModifier.final$
    ..docs.addAll(['/// A named destination resolved from a name.'])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..requiredParameters.addAll([
            navParam('pattern', refer('ZfaRoutePattern')),
            navParam('tabIndex', navNullable(refer('int'))),
          ])
          ..initializers.addAll([
            const Code('pattern = pattern'),
            const Code('tabIndex = tabIndex'),
          ]),
      ),
    )
    ..fields.addAll([
      navField('pattern', refer('ZfaRoutePattern')),
      navField('tabIndex', navNullable(refer('int'))),
    ]),
);

/// `_ResolvedMatch`.
Class _resolvedMatchClass() => Class(
  (b) => b
    ..name = '_ResolvedMatch'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// A location resolved to its kernel state and guard redirect.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..constant = true
          ..requiredParameters.addAll([
            navParam('state', refer('ZfaRouteState')),
            navParam(
              'redirect',
              navNullable(
                navFunction(navType('Future', [navNullable(refer('String'))]), [
                  refer('ZfaRouteState'),
                  refer('ZfaContext'),
                ]),
              ),
            ),
            navParam('tabIndex', navNullable(refer('int'))),
          ])
          ..initializers.addAll([
            const Code('state = state'),
            const Code('redirect = redirect'),
            const Code('tabIndex = tabIndex'),
          ]),
      ),
    )
    ..fields.addAll([
      navField('state', refer('ZfaRouteState')),
      navField(
        'redirect',
        navNullable(
          navFunction(navType('Future', [navNullable(refer('String'))]), [
            refer('ZfaRouteState'),
            refer('ZfaContext'),
          ]),
        ),
      ),
      navField(
        'tabIndex',
        navNullable(refer('int')),
        docs: [
          '/// The tab the match resolved to, or `null` for a shell/plain',
          '/// route.',
        ],
      ),
    ]),
);

/// `_StackEntry`: one page on the stack with an identity that outlives
/// its position.
Class _stackEntryClass() => Class(
  (b) => b
    ..name = '_StackEntry'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// One page on the stack: a stable identity plus its route state.',
      '///',
      '/// The page key derives from [id], never from the entry\'s index,',
      '/// so removing a middle route does not renumber the entries above',
      '/// it (a renumbered key disposes and recreates a live route).',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..requiredParameters.addAll([
            navParam('id', refer('int')),
            navParam('state', refer('ZfaRouteState')),
          ])
          ..initializers.addAll([
            const Code('id = id'),
            const Code('state = state'),
          ]),
      ),
    )
    ..fields.addAll([
      navField(
        'id',
        refer('int'),
        docs: ['/// The identity this entry keeps for its whole life.'],
      ),
      navField(
        'state',
        refer('ZfaRouteState'),
        docs: ['/// The route state this entry renders.'],
      ),
    ]),
);
