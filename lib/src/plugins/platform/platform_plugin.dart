/// The federated platform plugin (`zfa make platform`, issue #589).
///
/// Emits the platform/port contract a plugin exposes across the Dart/native
/// boundary:
///
/// - `<Pkg>Platform` — the inbound surface: whether a native implementation
///   answers ([isAvailable]) and the handler installation ([register]).
/// - `<Pkg>Port` — the outbound surface: send a named method with optional
///   arguments.
/// - `MethodChannel<Pkg>Platform` — the `MethodChannel` stub both surfaces are
///   driven through, in a Flutter-only library.
///
/// The two pure-Dart interfaces and the Flutter stub are separate libraries so
/// the interfaces stay analyzable in a pure-Dart package.
///
/// Emission is 100% `package:code_builder` and deterministic (AGENTS.md 2, 3).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/shared/naming.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../emitter_support.dart';

/// One federated platform the plugin scaffolds.
class PlatformSpec {
  /// Creates a platform named [name] speaking on [channel].
  const PlatformSpec({required this.name, this.channel});

  /// The platform name, e.g. `'Share'`; the types are `<Name>Platform` /
  /// `<Name>Port` and the stub is `MethodChannel<Name>Platform`.
  final String name;

  /// The method-channel name, defaulted to the snake-case [name].
  final String? channel;

  /// The channel the stub binds.
  String get resolvedChannel => channel ?? snakeCase(name);
}

/// Emits the federated platform/port scaffold for one [PlatformSpec].
class PlatformPlugin extends ZuraffaCodegenPlugin {
  /// Creates the plugin for [platform].
  PlatformPlugin({required this.platform});

  /// The platform to emit.
  final PlatformSpec platform;

  @override
  String get id => 'platform';

  @override
  String get name => 'Platform plugin (federated platform/port scaffold)';

  @override
  Set<Capability> get provides => const {};

  @override
  Set<Capability> get dependsOn => const {};

  /// The PascalCase platform name.
  String get _pascal => platform.name
      .split(RegExp(r'[_\-\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();

  /// The snake-case file stem.
  String get _stem =>
      snakeCase(platform.name.replaceAll(RegExp(r'[-\s]+'), '_'));

  /// The pure-Dart `<Pkg>Platform` / `<Pkg>Port` interfaces.
  Library platformLibrary() => Library(
    (b) => b
      ..body.addAll([
        Class(
          (c) => c
            ..name = '${_pascal}Platform'
            ..modifier = ClassModifier.interface
            ..abstract = true
            ..methods.addAll([
              Method(
                (m) => m
                  ..name = 'isAvailable'
                  ..type = MethodType.getter
                  ..returns = refer('bool'),
              ),
              Method(
                (m) => m
                  ..name = 'register'
                  ..returns = refer('Future<void>'),
              ),
            ]),
        ),
        Class(
          (c) => c
            ..name = '${_pascal}Port'
            ..modifier = ClassModifier.interface
            ..abstract = true
            ..methods.add(
              Method(
                (m) => m
                  ..name = 'send'
                  ..returns = refer('Future<void>')
                  ..requiredParameters.add(
                    Parameter(
                      (p) => p
                        ..name = 'method'
                        ..type = refer('String'),
                    ),
                  )
                  ..optionalParameters.add(
                    Parameter(
                      (p) => p
                        ..name = 'arguments'
                        ..named = false
                        ..type = TypeReference(
                          (t) => t
                            ..symbol = 'Map'
                            ..types.addAll([refer('String'), refer('Object?')])
                            ..isNullable = true,
                        ),
                    ),
                  ),
              ),
            ),
        ),
      ]),
  );

  /// The Flutter-only `MethodChannel<Pkg>Platform` stub.
  Library methodChannelLibrary() => Library((b) {
    b.directives.add(Directive.import('${_stem}_platform.dart'));
    b.body.add(
      Class(
        (c) => c
          ..name = 'MethodChannel${_pascal}Platform'
          ..modifier = ClassModifier.final$
          ..implements.addAll([
            refer('${_pascal}Platform'),
            refer('${_pascal}Port'),
          ])
          ..fields.add(
            Field(
              (f) => f
                ..name = '_channel'
                ..modifier = FieldModifier.final$
                ..type = refer(
                  'MethodChannel',
                  'package:flutter/services.dart',
                ),
            ),
          )
          ..constructors.add(
            Constructor(
              (ctor) => ctor
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'channel'
                      ..named = true
                      ..type = TypeReference(
                        (t) => t
                          ..symbol = 'MethodChannel'
                          ..url = 'package:flutter/services.dart'
                          ..isNullable = true,
                      ),
                  ),
                )
                ..initializers.add(
                  Code(
                    '_channel = channel ?? '
                    'const MethodChannel(${literalString(platform.resolvedChannel).code})',
                  ),
                ),
            ),
          )
          ..methods.addAll([
            Method(
              (m) => m
                ..name = 'isAvailable'
                ..type = MethodType.getter
                ..annotations.add(refer('override'))
                ..returns = refer('bool')
                ..body = const Code('return true;'),
            ),
            Method(
              (m) => m
                ..name = 'register'
                ..annotations.add(refer('override'))
                ..returns = refer('Future<void>')
                ..body = const Code(
                  "return _channel.invokeMethod<void>('register');",
                ),
            ),
            Method(
              (m) => m
                ..name = 'send'
                ..annotations.add(refer('override'))
                ..returns = refer('Future<void>')
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'method'
                      ..type = refer('String'),
                  ),
                )
                ..optionalParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'arguments'
                      ..named = false
                      ..type = TypeReference(
                        (t) => t
                          ..symbol = 'Map'
                          ..types.addAll([refer('String'), refer('Object?')])
                          ..isNullable = true,
                      ),
                  ),
                )
                ..body = const Code(
                  'return _channel.invokeMethod<void>(method, arguments);',
                ),
            ),
          ]),
      ),
    );
  });

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    return GenerationPlan(
      operations: [
        generatedFile(
          path: 'lib/src/platform/${_stem}_platform.dart',
          spec: platformLibrary(),
        ),
        generatedFile(
          path: 'lib/src/platform/method_channel_${_stem}_platform.dart',
          spec: methodChannelLibrary(),
        ),
      ],
    );
  }
}
