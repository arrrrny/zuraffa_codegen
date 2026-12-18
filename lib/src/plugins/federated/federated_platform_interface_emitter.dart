/// Emits the `_platform_interface` package of a federated plugin workspace
/// (zuraffa_codegen#751).
///
/// The contract package is the one every implementation extends: a
/// `PlatformInterface` with a private token, the typed failure and its mapper,
/// a recording fake and the conformance checks an implementation runs.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';
import 'federated_plugin_spec.dart';

/// The emitted part of one federated plugin workspace.
final class FederatedPlatformInterfaceEmitter {
  /// Creates the emitter for [spec].
  const FederatedPlatformInterfaceEmitter({required this.spec});

  /// The workspace to emit.
  final FederatedPluginSpec spec;
  List<FileOperation> files() => [
    interfacePubspec(),
    interfaceBarrel(),
    interfaceContract(),
    interfaceTesting(),
    interfaceTest(),
  ];

  /// `packages/<name>_platform_interface/pubspec.yaml`.
  FileOperation interfacePubspec() => _text(
    'packages/${spec.interfacePackage}/pubspec.yaml',
    _yaml([
      'name: ${spec.interfacePackage}',
      'description: The platform contract of the ${spec.packageName} federated '
          'plugin.',
      'version: ${spec.version}',
      'environment:',
      '  sdk: ^3.14.0',
      'resolution: workspace',
      'dependencies:',
      '  plugin_platform_interface: ^2.1.8',
      '  zuraffa_core: ${spec.coreVersion}',
      'dev_dependencies:',
      '  test: ^1.25.0',
    ]),
  );

  /// `packages/<name>_platform_interface/lib/<name>_platform_interface.dart`.
  FileOperation interfaceBarrel() => generatedFile(
    path: 'packages/${spec.interfacePackage}/lib/${spec.interfacePackage}.dart',
    spec: Library(
      (b) => b
        ..directives.addAll([
          Directive.export('src/${spec.packageName}_platform.dart'),
          Directive.export('testing.dart'),
        ]),
    ),
  );

  /// `.../lib/src/<name>_platform.dart` — the token-verified contract, its
  /// failure type and the one failure mapper every implementation wraps with.
  FileOperation interfaceContract() => generatedFile(
    path:
        'packages/${spec.interfacePackage}/lib/src/${spec.packageName}_platform.dart',
    spec: Library(
      (b) => b
        ..directives.add(
          Directive.import(
            'package:plugin_platform_interface/plugin_platform_interface.dart',
          ),
        )
        ..body.addAll([
          _platformContractClass(),
          _unimplementedClass(),
          _failureClass(),
          _failureMapperClass(),
        ]),
    ),
  );

  Class _platformContractClass() => Class(
    (c) => c
      ..name = spec.platformClass
      ..abstract = true
      ..extend = refer('PlatformInterface')
      ..constructors.add(
        Constructor(
          (ctor) => ctor..initializers.add(Code('super(token: _token)')),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_token'
            ..static = true
            ..modifier = FieldModifier.final$
            ..type = refer('Object')
            ..assignment = Code('Object()'),
        ),
        Field(
          (f) => f
            ..name = '_instance'
            ..static = true
            ..type = refer(spec.platformClass)
            ..assignment = Code('_Unimplemented${spec.platformClass}()'),
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'instance'
            ..type = MethodType.getter
            ..static = true
            ..returns = refer(spec.platformClass)
            ..body = Code('return _instance;'),
        ),
        Method(
          (m) => m
            ..name = 'instance'
            ..type = MethodType.setter
            ..static = true
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'instance'
                  ..type = refer(spec.platformClass),
              ),
            )
            ..body = Block.of([
              refer('PlatformInterface')
                  .property('verifyToken')
                  .call([refer('instance'), refer('_token')])
                  .statement,
              refer('_instance').assign(refer('instance')).statement,
            ]),
        ),
        Method(
          (m) => m
            ..name = 'invoke'
            ..modifier = MethodModifier.async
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
            ..body = refer('UnimplementedError')
                .call([literalString(r'$method has not been implemented.')])
                .thrown
                .statement,
        ),
        Method(
          (m) => m
            ..name = 'dispose'
            ..modifier = MethodModifier.async
            ..returns = refer('Future<void>')
            ..body = Block(),
        ),
      ]),
  );

  Class _unimplementedClass() => Class(
    (c) => c
      ..name = '_Unimplemented${spec.platformClass}'
      ..extend = refer(spec.platformClass),
  );

  Class _failureClass() => Class(
    (c) => c
      ..name = '${spec.pascalName}PlatformFailure'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('Exception'))
      ..constructors.add(
        Constructor(
          (ctor) => ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'code'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'message'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'cause'
                  ..named = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'code'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'message'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = 'cause'
            ..modifier = FieldModifier.final$
            ..type = refer('Object?'),
        ),
      ])
      ..methods.add(
        Method(
          (m) => m
            ..name = 'toString'
            ..annotations.add(refer('override'))
            ..returns = refer('String')
            ..body = literalString(
              '${spec.pascalName}PlatformFailure(\$code): \$message',
            ).returned.statement,
        ),
      ),
  );

  Class _failureMapperClass() => Class(
    (c) => c
      ..name = '${spec.pascalName}PlatformFailureMapper'
      ..abstract = true
      ..methods.add(
        Method(
          (m) => m
            ..name = 'map'
            ..static = true
            ..returns = refer('${spec.pascalName}PlatformFailure')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'error'
                  ..type = refer('Object'),
              ),
              Parameter(
                (p) => p
                  ..name = 'stackTrace'
                  ..type = refer('StackTrace'),
              ),
            ])
            ..body = refer('${spec.pascalName}PlatformFailure')
                .newInstance([], {
                  'code': literalString('platform'),
                  'message': literalString(r'$error'),
                  'cause': refer('error'),
                })
                .returned
                .statement,
        ),
      ),
  );

  /// `.../lib/testing.dart` — the recording fake plus the conformance checks.
  FileOperation interfaceTesting() => generatedFile(
    path: 'packages/${spec.interfacePackage}/lib/testing.dart',
    spec: Library(
      (b) => b
        ..directives.add(Directive.import('${spec.interfacePackage}.dart'))
        ..body.addAll([
          Class(
            (c) => c
              ..name = 'Fake${spec.platformClass}'
              ..modifier = ClassModifier.final$
              ..extend = refer(spec.platformClass)
              ..fields.add(
                Field(
                  (f) => f
                    ..name = 'invocations'
                    ..modifier = FieldModifier.final$
                    ..type = TypeReference(
                      (t) => t
                        ..symbol = 'List'
                        ..types.add(refer('String')),
                    )
                    ..assignment = Code('<String>[]'),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'invoke'
                    ..modifier = MethodModifier.async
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
                              ..types.addAll([
                                refer('String'),
                                refer('Object?'),
                              ])
                              ..isNullable = true,
                          ),
                      ),
                    )
                    ..body = Code('invocations.add(method);'),
                ),
              ),
          ),
          Method(
            (m) => m
              ..name = 'run${spec.pascalName}PlatformConformance'
              ..modifier = MethodModifier.async
              ..returns = refer('Future<void>')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'platform'
                    ..type = refer(spec.platformClass),
                ),
              )
              ..body = Block.of([
                refer('platform')
                    .property('invoke')
                    .call([literalString('conformance')])
                    .awaited
                    .statement,
                refer('platform')
                    .property('dispose')
                    .call([])
                    .awaited
                    .statement,
                refer('platform')
                    .property('dispose')
                    .call([])
                    .awaited
                    .statement,
              ]),
          ),
        ]),
    ),
  );

  /// The platform interface's own test: token verification and fake behavior.
  FileOperation interfaceTest() => generatedFile(
    path:
        'packages/${spec.interfacePackage}/test/${spec.packageName}_platform_test.dart',
    spec: Library(
      (b) => b
        ..directives.addAll([
          Directive.import('package:test/test.dart'),
          Directive.import(
            'package:${spec.interfacePackage}/${spec.interfacePackage}.dart',
          ),
        ])
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..body = Code(
                "test('the fake passes the platform conformance checks', () "
                'async {\n'
                '  await run${spec.pascalName}PlatformConformance(\n'
                '    Fake${spec.platformClass}(),\n'
                '  );\n'
                '});\n'
                "test('a subclass can replace the platform instance', () {\n"
                '  final fake = Fake${spec.platformClass}();\n'
                '  ${spec.platformClass}.instance = fake;\n'
                '  expect(${spec.platformClass}.instance, same(fake));\n'
                '});',
              ),
          ),
        ),
    ),
  );

  // ---------------------------------------------------------------------------
  // Platform implementation packages
  // ---------------------------------------------------------------------------

  /// One `<name>_<platform>` package: pubspec, barrel, implementation and test.
  /// A non-Dart file operation.
  static FileOperation _text(String path, String content) =>
      FileOperation.create(path: path, content: content);

  /// YAML lines with a trailing newline.
  static String _yaml(List<String> lines) => '${lines.join('\n')}\n';
}
