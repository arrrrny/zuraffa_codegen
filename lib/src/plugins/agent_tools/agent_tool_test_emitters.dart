part of 'agent_tools_plugin.dart';

/// The paired test-scaffold emitters of [AgentToolEmitter].
extension _AgentToolTestEmitters on _AgentToolEmitter {
  /// The test path paired with [tool]'s use case.
  String useCaseTestPath(AgentToolSpec tool) => _testPathFor(tool.useCasePath);

  /// The test path paired with [pack]'s descriptor library.
  String packTestPath(AgentToolPackSpec pack) => _testPathFor(pack.path);

  /// The paired scaffold for [tool]'s use case.
  Library useCaseTestLibrary(AgentToolPackSpec pack, AgentToolSpec tool) {
    final testPath = useCaseTestPath(tool);
    final useCaseUri = _uriOf(tool.useCasePath, from: testPath);
    final intentUri = _uriOf(tool.intentPath, from: testPath);
    final seamUri = _uriOf(seamPath, from: testPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(seamUri))
        ..directives.add(Directive.import(intentUri))
        ..directives.add(Directive.import(useCaseUri))
        ..body.addAll([
          Class(
            (c) => c
              ..name = '_FakeExecutor'
              ..modifier = ClassModifier.final$
              ..implements.add(
                TypeReference(
                  (t) => t
                    ..symbol = 'ZfaAgentToolExecutor'
                    ..url = seamUri
                    ..types.add(refer(tool.outputType)),
                ),
              )
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'execute'
                    ..annotations.add(refer('override'))
                    ..returns = refer('Future<${tool.outputType}>')
                    ..requiredParameters.addAll([
                      Parameter(
                        (p) => p
                          ..name = 'tool'
                          ..type = refer('String'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'arguments'
                          ..type = refer('Map<String, Object?>'),
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = const Code('throw UnimplementedError();'),
                ),
              ),
          ),
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block.statements.add(
                  refer('group').call([
                    literalString(tool.useCaseName),
                    Method(
                      (group) => group
                        ..body = Block(
                          (inner) => inner.statements.addAll([
                            refer('test').call([
                              literalString(
                                'extends the ZfaUseCase archetype over its '
                                'intent and output',
                              ),
                              Method(
                                (row) => row
                                  ..body = Block(
                                    (body) => body.statements.addAll([
                                      declareFinal(
                                            'proof',
                                            type: TypeReference(
                                              (t) => t
                                                ..symbol = 'List'
                                                ..types.add(
                                                  TypeReference(
                                                    (u) => u
                                                      ..symbol = 'ZfaUseCase'
                                                      ..url =
                                                          SpecUrls.zuraffaCore
                                                      ..types.addAll([
                                                        refer(tool.intentName),
                                                        refer(tool.outputType),
                                                      ]),
                                                  ),
                                                ),
                                            ),
                                          )
                                          .assign(
                                            literalList([
                                              refer(tool.useCaseName).call([
                                                refer('_FakeExecutor').call([]),
                                              ]),
                                            ]),
                                          )
                                          .statement,
                                      refer('expect').call([
                                        refer('proof'),
                                        refer('isNotEmpty'),
                                      ]).statement,
                                    ]),
                                  ),
                              ).closure,
                            ]).statement,
                            refer('test')
                                .call(
                                  [
                                    literalString(
                                      'executes the ${tool.name} tool through the '
                                      'executor',
                                    ),
                                    Method(
                                      (row) => row
                                        ..body = Block(
                                          (body) => body.statements.add(
                                            Code(
                                              '// TODO: construct '
                                              '${tool.useCaseName} with a fake '
                                              'ZfaAgentToolExecutor, call it with a\n'
                                              '// ${tool.intentName} and a '
                                              'ZfaContext, and assert the tool name\n'
                                              '// and arguments it forwards.\n',
                                            ),
                                          ),
                                        ),
                                    ).closure,
                                  ],
                                  {
                                    'skip': literalString(
                                      'scaffold: wire the generated use-case body',
                                    ),
                                  },
                                )
                                .statement,
                          ]),
                        ),
                    ).closure,
                  ]).statement,
                ),
              ),
          ),
        ]),
    );
  }

  /// The paired scaffold for [pack]'s descriptor library.
  Library packTestLibrary(AgentToolPackSpec pack) {
    final testPath = packTestPath(pack);
    final packUri = _uriOf(pack.path, from: testPath);
    return Library(
      (b) => b
        ..directives.add(Directive.import('package:test/test.dart'))
        ..directives.addAll([
          for (final tool in pack.tools)
            if (tool.arguments.every((argument) => _isNullable(argument.type)))
              Directive.import(_uriOf(tool.intentPath, from: testPath)),
        ])
        ..directives.add(Directive.import(packUri))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..body = Block(
                (block) => block.statements.add(
                  refer('group').call([
                    literalString(pack.name),
                    Method(
                      (group) => group
                        ..body = Block(
                          (inner) => inner.statements.addAll([
                            refer('test').call([
                              literalString('declares one descriptor per tool'),
                              Method(
                                (row) => row
                                  ..body = Block(
                                    (body) => body.statements.add(
                                      refer('expect').call([
                                        refer(pack.name)
                                            .property('tools')
                                            .property('map')
                                            .call([
                                              Method(
                                                (map) => map
                                                  ..lambda = true
                                                  ..requiredParameters.add(
                                                    Parameter(
                                                      (p) => p..name = 'tool',
                                                    ),
                                                  )
                                                  ..body = refer('tool')
                                                      .property('name')
                                                      .code,
                                              ).closure,
                                            ]),
                                        literalList([
                                          for (final tool in pack.tools)
                                            literalString(tool.name),
                                        ]),
                                      ]).statement,
                                    ),
                                  ),
                              ).closure,
                            ]).statement,
                            for (final tool in pack.tools)
                              refer('test').call([
                                literalString(
                                  'decodes the ${tool.name} wire arguments',
                                ),
                                Method(
                                  (row) => row
                                    ..body = Block(
                                      (body) => body.statements.addAll([
                                        declareFinal('tool')
                                            .assign(
                                              refer(pack.name)
                                                  .property('tools')
                                                  .property('firstWhere')
                                                  .call([
                                                    Method(
                                                      (find) => find
                                                        ..lambda = true
                                                        ..requiredParameters.add(
                                                          Parameter(
                                                            (p) => p
                                                              ..name =
                                                                  'descriptor',
                                                          ),
                                                        )
                                                        ..body =
                                                            refer('descriptor')
                                                                .property(
                                                                  'name',
                                                                )
                                                                .equalTo(
                                                                  literalString(
                                                                    tool.name,
                                                                  ),
                                                                )
                                                                .code,
                                                    ).closure,
                                                  ]),
                                            )
                                            .statement,
                                        // The empty wire map is the one input
                                        // every tool can be fed without
                                        // inventing a sample of each field
                                        // type: `fromWire` rejects it when a
                                        // declared argument is required and
                                        // non-nullable, and decodes it when
                                        // every argument is nullable.
                                        if (tool.arguments.every(
                                          (argument) =>
                                              _isNullable(argument.type),
                                        ))
                                          refer('expect').call([
                                            refer('tool')
                                                .property('decode')
                                                .call([literalMap(const {})]),
                                            refer('isA').call(
                                              const [],
                                              const {},
                                              [refer(tool.intentName)],
                                            ),
                                          ]).statement
                                        else
                                          refer('expect').call([
                                            Method(
                                              (throws) => throws
                                                ..lambda = true
                                                ..body = refer('tool')
                                                    .property('decode')
                                                    .call([
                                                      literalConstMap(const {}),
                                                    ])
                                                    .code,
                                            ).closure,
                                            refer('throwsStateError'),
                                          ]).statement,
                                      ]),
                                    ),
                                ).closure,
                              ]).statement,
                          ]),
                        ),
                    ).closure,
                  ]).statement,
                ),
              ),
          ),
        ),
    );
  }
}
