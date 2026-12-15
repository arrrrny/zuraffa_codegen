/// The `ZfaDeepLinkBuffer` emitter (split out of `RouteFactory`).
library;

import 'package:code_builder/code_builder.dart';

/// `ZfaDeepLinkBuffer` — the FIFO of OS deep links received before the app
/// is ready, emitted beside the router.
///
/// The top-level redirect parks every location while `isReady()` is false
/// and replays one per redirect pass afterwards, so a cold start onto a
/// nested route is not dropped by a router whose composition is not mounted
/// yet.
Class routeDeepLinkBufferClass() => Class(
  (b) => b
    ..name = 'ZfaDeepLinkBuffer'
    ..modifier = ClassModifier.final$
    ..docs.addAll([
      '/// Buffers cold-start deep links until the application is ready.',
    ])
    ..constructors.add(
      Constructor(
        (c) => c
          ..optionalParameters.add(
            Parameter(
              (p) => p
                ..name = 'homePath'
                ..named = true
                ..required = true
                ..toThis = true,
            ),
          ),
      ),
    )
    ..fields.addAll([
      Field(
        (f) => f
          ..name = 'homePath'
          ..modifier = FieldModifier.final$
          ..type = refer('String'),
      ),
      Field(
        (f) => f
          ..name = '_pending'
          ..modifier = FieldModifier.final$
          ..type = refer('List<String>')
          ..assignment = const Code('<String>[]'),
      ),
    ])
    ..methods.addAll([
      Method(
        (m) => m
          ..name = 'pending'
          ..type = MethodType.getter
          ..returns = refer('List<String>')
          ..body = const Code('return List<String>.unmodifiable(_pending);'),
      ),
      Method(
        (m) => m
          ..name = 'hasPending'
          ..type = MethodType.getter
          ..returns = refer('bool')
          ..body = const Code('return _pending.isNotEmpty;'),
      ),
      Method(
        (m) => m
          ..name = 'park'
          ..returns = refer('String')
          ..requiredParameters.add(
            Parameter(
              (p) => p
                ..name = 'location'
                ..type = refer('String'),
            ),
          )
          ..body = const Code(
            'if (location != homePath) {\n'
            '  _pending.add(location);\n'
            '}\n'
            'return homePath;',
          ),
      ),
      Method(
        (m) => m
          ..name = 'take'
          ..returns = refer('String?')
          ..body = const Code(
            'if (_pending.isEmpty) {\n'
            '  return null;\n'
            '}\n'
            'return _pending.removeAt(0);',
          ),
      ),
    ]),
);
