part of 'di_bootstrap_factory.dart';

/// The statement-list builders of the bootstrap `run` body, split out of
/// [_DiBootstrapRunEmitters] so every hand-written module stays under the
/// 500-line ceiling (module-size gate).
extension _DiBootstrapRunStatements on DiBootstrapFactory {
  /// One instantiation, one registration and one bookkeeping add per durable
  /// use case.
  List<String> _durableUseCaseStatements(DiBootstrapSpec spec) => <String>[
    for (final useCase in spec.durableUseCases) ...<String>[
      '  final ${useCase.fieldName} = ${useCase.useCaseClassName}(',
      '    taskRunner,',
      for (final argument in useCase.constructorArgs.entries)
        '    ${argument.key}: ${argument.value},',
      '  );',
      '  ${useCase.registerFunctionName}(taskRegistry, ${useCase.fieldName});',
      "  registeredTaskNames.add('${useCase.taskName}');",
    ],
  ];

  /// One `supervisor.registerUseCase<I, O>` per supervised intent, decoding
  /// through the generated `fromWire` boundary exactly as recovery does.
  List<String> _supervisedIntentStatements(DiBootstrapSpec spec) => <String>[
    for (final intent in spec.supervisedIntents) ...<String>[
      '  supervisor.registerUseCase<${intent.intentType}, ${intent.outputType}>(',
      "    intentName: '${intent.intentName}',",
      '    decodeIntent: (wire) =>',
      '        ${intent.intentType}.fromWire(',
      '          wire,',
      '          mode: ZorphyWireMode.strict,',
      '        ).getOrThrow(),',
      '    useCase: ${intent.useCaseParamName},',
      '  );',
    ],
  ];

  /// One typed `reactionBus.onSuccess<I, O>` per declared reaction.
  ///
  /// The registration is the architecture glue: the closure maps the matched
  /// `(event, outcome)` pair to the next intent, and [ReactionBindingSpec]
  /// carries the already-rendered expressions so this method stays a pure
  /// formatter.
  List<String> _reactionStatements(DiBootstrapSpec spec) => <String>[
    for (final reaction in spec.reactions) ...<String>[
      '  reactionBus.onSuccess<${reaction.inputType}, ${reaction.outputType}>(',
      '    (event, outcome) => ${reaction.toIntent},',
      '    reactionId: ${DiBootstrapFactory._quote(reaction.reactionId)},',
      if (reaction.maxDepth != null) '    maxDepth: ${reaction.maxDepth},',
      if (reaction.retryKey != null)
        '    retryKey: (event, outcome) => ${reaction.retryKey},',
      '  );',
    ],
  ];
}
