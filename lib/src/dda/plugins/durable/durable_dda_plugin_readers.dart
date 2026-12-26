part of 'durable_dda_plugin.dart';

extension _DurableDdaPluginReaders on DurableDdaPlugin {
  DurablePhase _readPhase(
    DecoratorAST node,
    DecoratorMethod method,
    DecoratorAnnotation annotation,
    String? taskInputType,
  ) {
    final name = _string(annotation.arguments['name']) ?? method.name;
    if (method.parameters.isEmpty || method.parameters.first.type.isEmpty) {
      throw ZfaMisuseError(
        'durable phase "$name" declares no typed input parameter',
        fixHint:
            'declare the phase as '
            'Future<Result<Output, AppFailure>> $name(Input input, '
            'ZfaPhaseRuntime runtime)',
      );
    }
    final inputType = method.parameters.first.type;
    final outputType = _resultValueType(method.returnType, phase: name);

    final compensate = _symbol(annotation.arguments['compensate']);
    if (compensate != null && node.method(compensate.name) == null) {
      throw ZfaMisuseError(
        'durable phase "$name" compensates with #${compensate.name}, which '
        'names no method on "${node.name}"',
        fixHint:
            'declare ${compensate.name}(committedOutput, runtime) on '
            '${node.name}, or drop `compensate:`',
      );
    }
    final compensatePending = _symbol(
      annotation.arguments['compensatePending'],
    );
    if (compensatePending != null &&
        node.method(compensatePending.name) == null) {
      throw ZfaMisuseError(
        'durable phase "$name" compensates its pending attempt with '
        '#${compensatePending.name}, which names no method on "${node.name}"',
        fixHint:
            'declare ${compensatePending.name}(pendingInput, runtime) on '
            '${node.name}, or drop `compensatePending:`',
      );
    }

    final children = _symbols(annotation.arguments['children']);
    final memoized = annotation.arguments['memoized'] == true;
    final concurrency = _concurrency(annotation.arguments['concurrency'], name);
    final partialFailures = _partialFailures(
      annotation.arguments['partialFailures'],
      name,
    );
    DurableFanOut? fanOut;
    var passesTaskInput = false;
    if (children.isNotEmpty) {
      if (children.length != 1) {
        throw ZfaMisuseError(
          'durable phase "$name" declares ${children.length} child '
          'declarations',
          fixHint: 'name exactly one child-map method in `children:`',
        );
      }
      final childMethod = node.method(children.single.name);
      if (childMethod == null) {
        throw ZfaMisuseError(
          'durable phase "$name" fans out to #${children.single.name}, which '
          'names no method on "${node.name}"',
          fixHint:
              'declare '
              'Map<String, ZfaTask<ChildInput, ChildOutput>> '
              '${children.single.name}(phaseInput) on ${node.name}',
        );
      }
      final childTypes = _childTypes(childMethod.returnType);
      final expectedParameters = partialFailures ? 4 : 3;
      if (method.parameters.length != expectedParameters) {
        final label = partialFailures
            ? 'partial-failure fan-out phase'
            : 'fan-out phase';
        throw ZfaMisuseError(
          '$label "$name" takes ${method.parameters.length} '
          'parameter(s)',
          fixHint: partialFailures
              ? 'declare it as '
                    'Future<Result<Output, AppFailure>> $name(Input input, '
                    'Map<String, ${childTypes.output}> committed, '
                    'Map<String, AppFailure> failed, '
                    'ZfaPhaseRuntime runtime)'
              : 'declare it as '
                    'Future<Result<Output, AppFailure>> $name(Input input, '
                    'Map<String, ${childTypes.output}> committed, '
                    'ZfaPhaseRuntime runtime)',
        );
      }
      final committedMapType = method.parameters[1].type;
      final mapOpen = committedMapType.indexOf('Map<');
      final committedArgs = mapOpen < 0
          ? const <String>[]
          : splitTopLevel(
              typeArguments(committedMapType, mapOpen + 'Map'.length),
            );
      if (committedArgs.length != 2 ||
          committedArgs.last.trim() != childTypes.output) {
        throw ZfaMisuseError(
          'fan-out phase "$name" takes "${method.parameters[1].type}" as its '
          'committed map, but #${childMethod.name} builds '
          'ZfaTask<..., ${childTypes.output}>',
          fixHint:
              'type the second parameter '
              'Map<String, ${childTypes.output}>',
        );
      }
      if (partialFailures) {
        final failedMapType = method.parameters[2].type;
        final failedOpen = failedMapType.indexOf('Map<');
        final failedArgs = failedOpen < 0
            ? const <String>[]
            : splitTopLevel(
                typeArguments(failedMapType, failedOpen + 'Map'.length),
              );
        if (failedArgs.length != 2 ||
            failedArgs.first.trim() != 'String' ||
            failedArgs.last.trim() != 'AppFailure') {
          throw ZfaMisuseError(
            'partial-failure fan-out phase "$name" takes "$failedMapType" as '
            'its failed map',
            fixHint: 'type the third parameter Map<String, AppFailure>',
          );
        }
      }
      if (memoized) {
        throw ZfaMisuseError(
          'fan-out phase "$name" is also memoized',
          fixHint:
              'drop `memoized: true` from a fan-out phase; each child '
              'already resumes from its own committed checkpoint',
        );
      }
      fanOut = DurableFanOut(
        childMapMethod: childMethod.name,
        childInputType: childTypes.input,
        childOutputType: childTypes.output,
        concurrency: concurrency,
        partialFailures: partialFailures,
      );
    } else {
      if (concurrency != 1 || partialFailures) {
        throw ZfaMisuseError(
          'durable phase "$name" declares fan-out metadata without children',
          fixHint: 'add `children: [#childTasks]` or drop the fan-out options',
        );
      }
      // A non-fan-out phase takes the chain input and the runtime, or — the
      // issue #1861 shape — the chain input, the ORIGINAL task input and the
      // runtime. The generator threads the task input to that extra parameter.
      final parameterCount = method.parameters.length;
      final threadsTaskInput =
          parameterCount == 3 &&
          method.parameters.last.type == 'ZfaPhaseRuntime' &&
          taskInputType != null &&
          method.parameters[1].type == taskInputType;
      if (parameterCount != 2 && !threadsTaskInput) {
        throw ZfaMisuseError(
          'durable phase "$name" declares $parameterCount parameters, but a '
          'non-fan-out phase takes the chain input and the runtime, or the '
          'chain input, the original task input and the runtime',
          fixHint:
              'declare it as '
              'Future<Result<Output, AppFailure>> $name(ChainInput input, '
              'ZfaPhaseRuntime runtime), or add the original task input as '
              'the single parameter between them: '
              '$name(ChainInput input, TaskInput original, '
              'ZfaPhaseRuntime runtime)',
        );
      }
      passesTaskInput = threadsTaskInput;
    }

    DurableCodec? codec(String argument, String signature) => _readCodec(
      node,
      annotation.arguments[argument],
      argument: argument,
      annotation: '@ZfaPhase',
      parameters: 2,
      signature: signature,
      fileSystem: fileSystem,
    );

    return DurablePhase(
      name: name,
      inputType: inputType,
      outputType: outputType,
      serviceField: dependencyFieldName(node.name),
      executeMethod: method.name,
      compensateMethod: compensate?.name,
      compensatePendingMethod: compensatePending?.name,
      // A private @ZfaPhase method cannot be called from the generated library
      // (library privacy), so the emitter routes it through a same-library
      // wrapper appended to the annotated library (issue #1760).
      executeWrapper: DurableDdaPlugin._wrapperName(node.name, method.name),
      compensateWrapper: compensate == null
          ? null
          : DurableDdaPlugin._wrapperName(node.name, compensate.name),
      compensatePendingWrapper: compensatePending == null
          ? null
          : DurableDdaPlugin._wrapperName(node.name, compensatePending.name),
      call: DurablePhaseCall.phaseRuntime,
      memoized: memoized,
      fanOut: fanOut,
      passesTaskInput: passesTaskInput,
      // Custom wire codecs: a top-level function name for any phase wire, or
      // a declaration method that also receives the task input, so a
      // hand-tuned strict decoder or a runtime-resolved registry codec
      // replaces the hardcoded `.fromWire(...).getOrThrow()` / `.toWire()`.
      decodeInput: codec(
        'decodeInput',
        '(taskInput, Map<String, Object?> wire)',
      ),
      encodeInput: codec('encodeInput', '(taskInput, $inputType value)'),
      decodeOutput: codec(
        'decodeOutput',
        '(taskInput, Map<String, Object?> wire)',
      ),
      encodeOutput: codec('encodeOutput', '(taskInput, $outputType value)'),
    );
  }

  /// The import URI of every type the emitted use case names.
  ///
  /// The annotated library is the default because the generated file is
  /// colocated with it. A type the source imported from elsewhere resolves to
  /// that import's URI instead (followed through re-exports and parts), so a
  /// phase input declared in a sibling file or a foreign package imports
  /// exactly the library the source imported. An explicit [typeImports]
  /// override always wins.
  Map<String, String> _typeImportsFor(DecoratorAST node, DeclaredTask task) {
    final origin = node.origin;
    if (origin == null) return typeImports;
    final sourceUri = p.basename(origin);
    final resolver = fileSystem == null
        ? null
        : TypeImportResolver(
            fileSystem: fileSystem!,
            origin: origin,
            imports: node.imports,
          );
    final defaults = <String, String>{node.name: sourceUri};
    for (final type in <String>[
      task.inputType,
      task.outputType,
      for (final phase in task.phases) ...<String>[
        phase.inputType,
        phase.outputType,
        if (phase.fanOut != null) ...<String>[
          phase.fanOut!.childInputType,
          phase.fanOut!.childOutputType,
        ],
      ],
    ]) {
      if (defaults.containsKey(type) || typeImports.containsKey(type)) {
        continue;
      }
      defaults[type] = resolver?.uriFor(type) ?? sourceUri;
    }
    return <String, String>{...defaults, ...typeImports};
  }

  /// The guard a `@ZfaPhase` declares, or null when it declares none.
  ///
  /// `idempotent: true` turns the guard on; `replaySafe`, `journalFirst`,
  /// `commitOnTerminalFailure` and `idempotencyKey` configure it. A knob
  /// without `idempotent: true`, or a value of the wrong shape, is refused
  /// instead of silently dropped, so a declared fence is never lost.
  UseCaseDurableGuardSpec? _readGuard(
    String phase,
    DecoratorAnnotation annotation,
  ) {
    final arguments = annotation.arguments;
    final idempotent = arguments['idempotent'];
    if (idempotent != null && idempotent is! bool) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotent: $idempotent, which is '
        'not a bool',
        fixHint: 'write `idempotent: true` to fence the phase',
      );
    }
    const knobs = <String>[
      'replaySafe',
      'journalFirst',
      'commitOnTerminalFailure',
      'idempotencyKey',
    ];
    if (idempotent != true) {
      final declared = <String>[
        for (final knob in knobs)
          if (arguments.containsKey(knob)) knob,
      ];
      if (declared.isNotEmpty) {
        throw ZfaMisuseError(
          'durable phase "$phase" declares ${declared.join(', ')} without '
          'idempotent: true',
          fixHint:
              'those knobs configure the idempotency guard; turn it on with '
              '`idempotent: true`',
        );
      }
      return null;
    }
    bool flag(String name, bool fallback) {
      if (!arguments.containsKey(name)) return fallback;
      final value = arguments[name];
      if (value is! bool) {
        throw ZfaMisuseError(
          'durable phase "$phase" declares $name: $value, which is not a bool',
          fixHint: 'pass true or false',
        );
      }
      return value;
    }

    final key = arguments['idempotencyKey'];
    if (key != null && key is! String) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: $key, which is not '
        'a string expression',
        fixHint:
            'pass a Dart expression string evaluated in the phase scope, or '
            'omit it to use runtime.idempotencyKey()',
      );
    }
    if (key is String) _validateIdempotencyKey(key, phase: phase);
    return UseCaseDurableGuardSpec(
      journalFirst: flag('journalFirst', true),
      commitOnTerminalFailure: flag('commitOnTerminalFailure', true),
      replayPolicy: flag('replaySafe', false)
          ? UseCaseReplayPolicy.safe
          : UseCaseReplayPolicy.unsafe,
      idempotencyKeyTemplate: key as String?,
    );
  }

  /// The identifiers an `idempotencyKey` template may name: the emitted phase
  /// closure's own parameters (see [UseCaseDurableGuardSpec]).
  static const Set<String> _idempotencyKeyScope = <String>{
    'stepInput',
    'runtime',
  };

  /// Refuses an `idempotencyKey` that is not one expression over the phase
  /// scope.
  ///
  /// The template is spliced verbatim into `requestId: <template>` inside the
  /// emitted `(stepInput, runtime)` closure, so a malformed expression or a
  /// name outside [_idempotencyKeyScope] would reach the generated source and
  /// fail there as an opaque compile error instead of a [ZfaMisuseError].
  static void _validateIdempotencyKey(
    String template, {
    required String phase,
  }) {
    final trimmed = template.trim();
    if (trimmed.isEmpty) return;
    const fixHint =
        'pass one expression over the phase scope, e.g. '
        '"runtime.idempotencyKey(\'commit\')" or "stepInput.<field>"';
    final CompilationUnit unit;
    try {
      unit = FileParser.parseStrict('final _zfaKey = $trimmed;');
    } on FileParserException {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
        'not a Dart expression',
        fixHint: fixHint,
      );
    }
    final declaration = unit.declarations.length == 1
        ? unit.declarations.single
        : null;
    final variable =
        declaration is TopLevelVariableDeclaration &&
            declaration.variables.variables.length == 1
        ? declaration.variables.variables.single
        : null;
    final expression = variable?.initializer;
    if (expression == null) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which is '
        'not exactly one Dart expression',
        fixHint: fixHint,
      );
    }
    final named = _NamedIdentifiers();
    expression.accept(named);
    final unknown = named.names.difference(_idempotencyKeyScope).toList()
      ..sort();
    if (unknown.isNotEmpty) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares idempotencyKey: "$trimmed", which '
        'names ${unknown.map((name) => '"$name"').join(', ')} outside the '
        'phase scope',
        fixHint: fixHint,
      );
    }
  }

  /// The `O` of a `Future<Result<O, AppFailure>>` return type.
  String _resultValueType(String returnType, {required String phase}) {
    final open = returnType.indexOf('Result<');
    if (open < 0) {
      throw ZfaMisuseError(
        'durable phase "$phase" returns "$returnType", which is not a Result',
        fixHint:
            'declare it as Future<Result<Output, AppFailure>> so the '
            'generated phase has a wire-encodable output',
      );
    }
    final arguments = typeArguments(returnType, open + 'Result'.length);
    final value = splitTopLevel(arguments).first.trim();
    if (value.isEmpty) {
      throw ZfaMisuseError(
        'durable phase "$phase" returns a Result with no value type',
        fixHint:
            'name the committed output type: '
            'Future<Result<Output, AppFailure>>',
      );
    }
    return value;
  }

  /// The `ChildInput` / `ChildOutput` of a
  /// `Map<String, ZfaTask<ChildInput, ChildOutput>>` return type.
  ({String input, String output}) _childTypes(String returnType) {
    final mapOpen = returnType.indexOf('Map<');
    final taskOpen = returnType.indexOf('ZfaTask<');
    if (mapOpen < 0 || taskOpen < 0) {
      throw ZfaMisuseError(
        'child-map method returns "$returnType"',
        fixHint: 'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
      );
    }
    final mapArguments = splitTopLevel(
      typeArguments(returnType, mapOpen + 'Map'.length),
    );
    final taskType = mapArguments.last.trim();
    final taskArguments = splitTopLevel(
      typeArguments(taskType, taskType.indexOf('ZfaTask<') + 'ZfaTask'.length),
    );
    if (taskArguments.length != 2) {
      throw ZfaMisuseError(
        'child-map value "$taskType" is not a ZfaTask<ChildInput, ChildOutput>',
        fixHint: 'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
      );
    }
    return (input: taskArguments[0].trim(), output: taskArguments[1].trim());
  }

  String? _string(Object? value) => value is String ? value : null;

  /// The fan-out concurrency: absent means the historical sequential loop.
  int _concurrency(Object? value, String phase) {
    if (value == null) return 1;
    if (value is! int || value < 1) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares concurrency "$value"',
        fixHint: 'set `concurrency` to 1 (sequential) or more',
      );
    }
    return value;
  }

  /// The partial-failure flag: absent means fail-fast.
  bool _partialFailures(Object? value, String phase) {
    if (value == null) return false;
    if (value is! bool) {
      throw ZfaMisuseError(
        'durable phase "$phase" declares partialFailures "$value"',
        fixHint: 'set `partialFailures` to true or false',
      );
    }
    return value;
  }

  DecoratorSymbol? _symbol(Object? value) =>
      value is DecoratorSymbol ? value : null;

  List<DecoratorSymbol> _symbols(Object? value) => <DecoratorSymbol>[
    if (value is List)
      for (final element in value)
        if (element is DecoratorSymbol) element,
  ];
}

/// Collects the identifiers an expression names as values.
///
/// A property name, a method name and a named-argument label are not
/// references: `runtime.idempotencyKey('x')` names only `runtime`.
final class _NamedIdentifiers extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_isReference(node)) names.add(node.name);
    super.visitSimpleIdentifier(node);
  }

  static bool _isReference(SimpleIdentifier node) => switch (node.parent) {
    PrefixedIdentifier(:final identifier) => !identical(identifier, node),
    PropertyAccess(:final propertyName) => !identical(propertyName, node),
    MethodInvocation(:final methodName) => !identical(methodName, node),
    Label() => false,
    _ => true,
  };
}
