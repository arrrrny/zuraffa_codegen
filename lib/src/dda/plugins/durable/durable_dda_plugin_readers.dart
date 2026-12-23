part of 'durable_dda_plugin.dart';

extension _DurableDdaPluginReaders on DurableDdaPlugin {
  DurablePhase _readPhase(
    DecoratorAST node,
    DecoratorMethod method,
    DecoratorAnnotation annotation,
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

    final children = _symbols(annotation.arguments['children']);
    final memoized = annotation.arguments['memoized'] == true;
    final concurrency = _concurrency(annotation.arguments['concurrency'], name);
    final partialFailures = _partialFailures(
      annotation.arguments['partialFailures'],
      name,
    );
    DurableFanOut? fanOut;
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
    } else if (concurrency != 1 || partialFailures) {
      throw ZfaMisuseError(
        'durable phase "$name" declares fan-out metadata without children',
        fixHint: 'add `children: [#childTasks]` or drop the fan-out options',
      );
    }

    return DurablePhase(
      name: name,
      inputType: inputType,
      outputType: outputType,
      serviceField: dependencyFieldName(node.name),
      executeMethod: method.name,
      compensateMethod: compensate?.name,
      call: DurablePhaseCall.phaseRuntime,
      memoized: memoized,
      fanOut: fanOut,
    );
  }

  /// The import URI of every type the emitted use case names: the annotated
  /// source library by default, because the generated file is colocated with
  /// it.
  Map<String, String> _typeImportsFor(DecoratorAST node, DeclaredTask task) {
    final origin = node.origin;
    if (origin == null) return typeImports;
    final sourceUri = p.basename(origin);
    final defaults = <String, String>{
      node.name: sourceUri,
      task.inputType: sourceUri,
      task.outputType: sourceUri,
      for (final phase in task.phases) ...<String, String>{
        phase.inputType: sourceUri,
        phase.outputType: sourceUri,
        if (phase.fanOut != null) ...<String, String>{
          phase.fanOut!.childInputType: sourceUri,
          phase.fanOut!.childOutputType: sourceUri,
        },
      },
    };
    return <String, String>{...defaults, ...typeImports};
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
