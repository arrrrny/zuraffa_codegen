/// The federated platform plugin (`zfa make platform`, issue #589; typed
/// desktop/FFI/headless-daemon lifecycle in issue #769).
///
/// Emits the platform/port contract a plugin exposes across the Dart/native
/// boundary:
///
/// - `<Pkg>LifecycleState` / `<Pkg>DesktopPlatform` — the typed lifecycle and
///   desktop host vocabulary.
/// - `<Pkg>DesktopLifecycle` + `<Pkg>DesktopBridge` — the desktop lifecycle
///   seam: the FFI entry symbol, the headless-daemon service, the current
///   state and the exit request, with **no `dart:ffi` import** (an app swaps in
///   its own binding; the emitted stub stays analyzable everywhere).
/// - `<Pkg>Platform` — the inbound surface: availability, the lifecycle
///   stream, handler installation ([register]) and teardown ([dispose]).
/// - `<Pkg>Port` — the outbound surface: send a named method with optional
///   arguments and receive the typed answer.
/// - `MethodChannel<Pkg>Platform` — the `MethodChannel` stub both surfaces are
///   driven through, in a Flutter-only library.
///
/// The pure-Dart interfaces and the Flutter stub are separate libraries so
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
import 'platform_method_channel.dart';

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

  /// The lifecycle enum type, e.g. `ShareLifecycleState`.
  String get _lifecycle => '${_pascal}LifecycleState';

  /// The desktop host enum type, e.g. `ShareDesktopPlatform`.
  String get _desktop => '${_pascal}DesktopPlatform';

  /// The desktop lifecycle interface, e.g. `ShareDesktopLifecycle`.
  String get _desktopLifecycle => '${_pascal}DesktopLifecycle';

  /// The desktop bridge, e.g. `ShareDesktopBridge`.
  String get _desktopBridge => '${_pascal}DesktopBridge';

  /// The pure-Dart `<Pkg>Platform` / `<Pkg>Port` interfaces and the desktop
  /// lifecycle vocabulary.
  Library platformLibrary() => Library(
    (b) => b
      ..body.addAll([
        Enum(
          (e) => e
            ..name = _lifecycle
            ..docs.addAll([
              '/// The process lifecycle a federated platform reports.',
            ])
            ..values.addAll([
              for (final value in const [
                'detached',
                'resumed',
                'inactive',
                'hidden',
                'paused',
              ])
                EnumValue((v) => v..name = value),
            ]),
        ),
        Enum(
          (e) => e
            ..name = _desktop
            ..docs.addAll(['/// The desktop host a platform runs on.'])
            ..values.addAll([
              for (final value in const [
                'unknown',
                'linux',
                'macos',
                'windows',
              ])
                EnumValue((v) => v..name = value),
            ]),
        ),
        Class(
          (c) => c
            ..name = _desktopLifecycle
            ..modifier = ClassModifier.interface
            ..abstract = true
            ..docs.addAll([
              '/// The typed desktop/FFI/headless-daemon lifecycle.',
              '///',
              '/// It names the native entry symbol and the daemon service',
              '/// instead of hiding them behind an untyped `MethodChannel`,',
              '/// and it imports no `dart:ffi`: a host that owns a real',
              '/// binding implements this seam.',
            ])
            ..methods.addAll([
              Method(
                (m) => m
                  ..name = 'platform'
                  ..type = MethodType.getter
                  ..returns = refer(_desktop),
              ),
              Method(
                (m) => m
                  ..name = 'ffiSymbol'
                  ..type = MethodType.getter
                  ..returns = refer('String'),
              ),
              Method(
                (m) => m
                  ..name = 'daemonService'
                  ..type = MethodType.getter
                  ..returns = refer('String'),
              ),
              Method(
                (m) => m
                  ..name = 'isHeadless'
                  ..type = MethodType.getter
                  ..returns = refer('bool'),
              ),
              Method(
                (m) => m
                  ..name = 'currentState'
                  ..returns = refer('Future<$_lifecycle>'),
              ),
              Method(
                (m) => m
                  ..name = 'requestExit'
                  ..returns = refer('Future<bool>'),
              ),
            ]),
        ),
        Class(
          (c) => c
            ..name = _desktopBridge
            ..modifier = ClassModifier.final$
            ..implements.add(refer(_desktopLifecycle))
            ..docs.addAll([
              '/// The default desktop lifecycle: a typed view over the host',
              '/// platform, the FFI entry symbol and the headless-daemon',
              '/// service.',
              '///',
              '/// It carries no `dart:ffi` import on purpose: the emitted stub',
              '/// must analyze in every consumer, and an app swaps in its own',
              '/// binding by implementing [$_desktopLifecycle].',
            ])
            ..constructors.add(
              Constructor(
                (ctor) => ctor
                  ..constant = true
                  ..optionalParameters.addAll([
                    Parameter(
                      (p) => p
                        ..name = 'platform'
                        ..named = true
                        ..toThis = true
                        ..defaultTo = Code('$_desktop.unknown'),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'ffiSymbol'
                        ..named = true
                        ..toThis = true
                        ..defaultTo = Code("'${_stem}_init'"),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'daemonService'
                        ..named = true
                        ..toThis = true
                        ..defaultTo = Code("'${_stem}_daemon'"),
                    ),
                    Parameter(
                      (p) => p
                        ..name = 'isHeadless'
                        ..named = true
                        ..toThis = true
                        ..defaultTo = const Code('false'),
                    ),
                  ]),
              ),
            )
            ..fields.addAll([
              _field(_desktop, 'platform', override: true),
              _field('String', 'ffiSymbol', override: true),
              _field('String', 'daemonService', override: true),
              _field('bool', 'isHeadless', override: true),
            ])
            ..methods.addAll([
              Method(
                (m) => m
                  ..name = 'currentState'
                  ..annotations.add(refer('override'))
                  ..returns = refer('Future<$_lifecycle>')
                  ..modifier = MethodModifier.async
                  ..body = Code(
                    'return platform == $_desktop.unknown\n'
                    '    ? $_lifecycle.detached\n'
                    '    : $_lifecycle.resumed;',
                  ),
              ),
              Method(
                (m) => m
                  ..name = 'requestExit'
                  ..annotations.add(refer('override'))
                  ..returns = refer('Future<bool>')
                  ..modifier = MethodModifier.async
                  ..body = Code(
                    'return isHeadless || platform != $_desktop.unknown;',
                  ),
              ),
            ]),
        ),
        _platformInterface(),
        _portInterface(),
      ]),
  );

  /// The inbound `<Pkg>Platform` interface.
  Class _platformInterface() => Class(
    (c) => c
      ..name = '${_pascal}Platform'
      ..modifier = ClassModifier.interface
      ..abstract = true
      ..docs.addAll([
        '/// The inbound surface a native implementation answers.',
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'isAvailable'
            ..type = MethodType.getter
            ..returns = refer('bool'),
        ),
        Method(
          (m) => m
            ..name = 'lifecycle'
            ..type = MethodType.getter
            ..returns = refer('Stream<$_lifecycle>'),
        ),
        Method(
          (m) => m
            ..name = 'register'
            ..returns = refer('Future<void>'),
        ),
        Method(
          (m) => m
            ..name = 'dispose'
            ..returns = refer('Future<void>'),
        ),
      ]),
  );

  /// The outbound `<Pkg>Port` interface.
  Class _portInterface() => Class(
    (c) => c
      ..name = '${_pascal}Port'
      ..modifier = ClassModifier.interface
      ..abstract = true
      ..docs.addAll([
        '/// The outbound surface: a typed answer per named method.',
      ])
      ..methods.add(
        Method(
          (m) => m
            ..name = 'send'
            ..returns = refer('Future<Object?>')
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
  );

  /// The Flutter-only `MethodChannel<Pkg>Platform` stub.
  Library methodChannelLibrary() => methodChannelPlatformLibrary(
    pascal: _pascal,
    stem: _stem,
    lifecycleType: _lifecycle,
    desktopLifecycle: _desktopLifecycle,
    desktopBridge: _desktopBridge,
    channel: platform.resolvedChannel,
  );

  /// A `final` field of [type] named [name].
  Field _field(String type, String name, {bool override = false}) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type)
      ..annotations.addAll([if (override) refer('override')]),
  );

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
