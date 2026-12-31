part of 'agent_tools_plugin.dart';

/// The command, pack and seam emitters of [AgentToolEmitter].
extension _AgentToolCommandEmitters on _AgentToolEmitter {
  /// The executor seam and the tool descriptor, shared by every pack.
  Library seamLibrary() {
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.addAll([
          if (!kernelReexportsZorphyAnnotation(coreVersion))
            Directive.import(SpecUrls.zorphyAnnotation),
        ])
        ..body.addAll([
          Class(
            (c) => c
              ..name = 'ZfaAgentToolExecutor'
              ..abstract = true
              ..modifier = ClassModifier.interface
              ..types.add(refer('O'))
              ..methods.add(
                Method(
                  (m) => m
                    ..name = 'execute'
                    ..returns = refer('Future<O>')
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
                    ]),
                ),
              ),
          ),
          Class(
            (c) => c
              ..name = 'ZfaAgentToolDescriptor'
              ..modifier = ClassModifier.final$
              ..fields.addAll([
                finalField(name: 'name', type: refer('String')),
                finalField(name: 'description', type: refer('String')),
                finalField(
                  name: 'decode',
                  type: refer(
                    'ZorphyIntentBase Function(Map<String, Object?>)',
                  ),
                ),
              ])
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..constant = true
                    ..optionalParameters.addAll([
                      for (final field in const [
                        'name',
                        'description',
                        'decode',
                      ])
                        Parameter(
                          (p) => p
                            ..name = field
                            ..named = true
                            ..required = true
                            ..toThis = true,
                        ),
                    ]),
                ),
              ),
          ),
        ]),
    );
  }

  /// The ephemeral use case that validates [tool]'s arguments and executes it.
  Library useCaseLibrary(AgentToolPackSpec pack, AgentToolSpec tool) {
    final intentUri = _uriOf(tool.intentPath, from: tool.useCasePath);
    final seamUri = _uriOf(seamPath, from: tool.useCasePath);
    final intentRef = refer(tool.intentName, intentUri);
    final executorRef = TypeReference(
      (t) => t
        ..symbol = 'ZfaAgentToolExecutor'
        ..url = seamUri
        ..types.add(refer(tool.outputType)),
    );
    return Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..directives.add(Directive.import(seamUri))
        ..directives.add(Directive.import(intentUri))
        ..body.add(
          Class(
            (c) => c
              ..name = tool.useCaseName
              ..modifier = ClassModifier.final$
              ..extend = TypeReference(
                (t) => t
                  ..symbol = 'ZfaUseCase'
                  ..url = SpecUrls.zuraffaCore
                  ..types.addAll([intentRef, refer(tool.outputType)]),
              )
              ..fields.add(finalField(name: '_executor', type: executorRef))
              ..constructors.add(
                Constructor(
                  (ctor) => ctor
                    ..requiredParameters.add(
                      Parameter(
                        (p) => p
                          ..name = '_executor'
                          ..toThis = true,
                      ),
                    ),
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
                          ..name = 'intent'
                          ..type = intentRef,
                      ),
                      Parameter(
                        (p) => p
                          ..name = 'ctx'
                          ..type = _zfaContext(),
                      ),
                    ])
                    ..body = Code(
                      "return _executor.execute('${tool.name}', "
                      'intent.toWire(), ctx);',
                    ),
                ),
              ),
          ),
        ),
    );
  }

  /// The `@ZorphyIntent` command library for [tool].
  Library intentLibrary(AgentToolSpec tool) {
    final stem = p.basenameWithoutExtension(tool.intentPath);
    final annotationUri = zorphyRootAnnotationUri(coreVersion);
    return Library(
      (b) => b
        ..directives.add(Directive.import(annotationUri))
        ..directives.add(Directive.part('$stem.zorphy.dart'))
        ..body.add(
          Class(
            (c) => c
              ..name = '\$${tool.intentName}'
              ..abstract = true
              ..annotations.add(
                refer(
                  'ZorphyIntent',
                  annotationUri,
                ).call(const [], {'replaySafe': literalBool(tool.replaySafe)}),
              )
              ..methods.addAll([
                for (final field in tool.arguments)
                  Method(
                    (m) => m
                      ..name = field.name
                      ..type = MethodType.getter
                      ..returns = refer(field.type),
                  ),
              ]),
          ),
        ),
    );
  }

  /// The neutral pack descriptor: the tool descriptors and the pack itself.
  /// The executor seam lives in [seamLibrary], emitted once per plan.
  Library packLibrary(AgentToolPackSpec pack) {
    final intentUris = <String, String>{
      for (final tool in pack.tools)
        tool.intentName: _uriOf(tool.intentPath, from: pack.path),
    };
    final seamUri = _uriOf(seamPath, from: pack.path);
    return Library(
      (b) => b
        ..directives.add(Directive.import(seamUri))
        ..directives.add(Directive.import(zorphyRootAnnotationUri(coreVersion)))
        ..directives.addAll([
          for (final uri in intentUris.values.toSet()) Directive.import(uri),
        ])
        ..body.add(
          Class(
            (c) => c
              ..name = pack.name
              ..abstract = true
              ..modifier = ClassModifier.final$
              ..fields.addAll([
                Field(
                  (f) => f
                    ..name = 'name'
                    ..static = true
                    ..modifier = FieldModifier.constant
                    ..type = refer('String')
                    ..assignment = literalString(pack.agent).code,
                ),
                Field(
                  (f) => f
                    ..name = 'description'
                    ..static = true
                    ..modifier = FieldModifier.constant
                    ..type = refer('String')
                    ..assignment = SpecLibrary.dartStringLiteral(
                      pack.description,
                    ).code,
                ),
                Field(
                  (f) => f
                    ..name = 'tools'
                    ..static = true
                    ..modifier = FieldModifier.final$
                    ..type = TypeReference(
                      (t) => t
                        ..symbol = 'List'
                        ..types.add(refer('ZfaAgentToolDescriptor')),
                    )
                    ..assignment = literalList([
                      for (final tool in pack.tools)
                        refer('ZfaAgentToolDescriptor').call([], {
                          'name': literalString(tool.name),
                          'description': SpecLibrary.dartStringLiteral(
                            tool.description,
                          ),
                          'decode': Method(
                            (m) => m
                              ..lambda = true
                              ..requiredParameters.add(
                                Parameter(
                                  (p) => p
                                    ..name = 'arguments'
                                    ..type = refer('Map<String, Object?>'),
                                ),
                              )
                              ..body = Code(
                                '${tool.intentName}.fromWire(arguments, '
                                'mode: ZorphyWireMode.strict).getOrThrow()',
                              ),
                          ).closure,
                        }),
                    ]).code,
                ),
              ]),
          ),
        ),
    );
  }
}
