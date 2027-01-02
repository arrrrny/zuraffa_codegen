part of 'plugin_from_step.dart';

UseCaseSpec _useCaseSpec(MakeStep step) {
  final target = _requireTarget(step);
  final spec = _mergeDefaults(step);
  final kindName = _optionalString(step, 'kind', spec['kind']) ?? 'use';
  final kind = UseCaseKind.values.firstWhere(
    (k) => k.name == kindName,
    orElse: () => throw CliUsageException(
      'unknown use case kind "$kindName" '
      '(expected use|watch|sync|background|plain)',
    ),
  );
  final dependencies = <String>[
    for (final dep in _listOrEmpty(step, 'dependencies', spec['dependencies']))
      if (dep is String && dep.trim().isNotEmpty) dep.trim(),
  ];

  // A use case is durable when the spec asks for it, or when it carries the
  // durable structure (identityFields or phases). Without either it is the
  // ephemeral archetype subclass (zuraffa_codegen#486). Either half alone is
  // still durable intent: the guards below then name the missing half, so the
  // operator gets exit 2 and a fix line instead of a silently downgraded
  // artifact. The grammar — not the plugin — reports an incomplete durable
  // spec, so no stack trace comes from deep inside planning.
  //
  // An explicit `durable: false` may still declare ONE phase: the ephemeral
  // archetype has no checkpoint graph, but the phase names the port call its
  // `execute` body wires (zuraffa_codegen#574). More than one phase is a
  // durable task, and identity fields have no ephemeral meaning.
  final identityFields = <String>[
    for (final field in _listOrEmpty(
      step,
      'identityFields',
      spec['identityFields'],
    ))
      if (field is String && field.isNotEmpty) field,
  ];
  final phases = <DurablePhase>[
    for (final raw in _listOrEmpty(step, 'phases', spec['phases']))
      if (raw is Map) _durablePhase(raw, step),
  ];
  final requestedDurable = spec['durable'];
  if (requestedDurable != null && requestedDurable is! bool) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-boolean "durable" '
      '(${requestedDurable.runtimeType}): expected true or false',
    );
  }
  final hasDurableStructure = identityFields.isNotEmpty || phases.isNotEmpty;
  if (requestedDurable == false && identityFields.isNotEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" sets "durable": false but declares '
      '"identityFields"; drop the identity fields or the flag',
    );
  }
  final durable = requestedDurable is bool
      ? requestedDurable
      : hasDurableStructure;
  if (durable && identityFields.isEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" needs non-empty "identityFields"',
    );
  }
  if (durable && phases.isEmpty) {
    throw CliUsageException(
      'usecase "${step.label}" needs at least one phase in "phases"',
    );
  }
  final outputType = _trimmed(spec['outputType']) ?? target;
  // #2758: `--params` sets the execute input. A bare type becomes the input
  // type; a multi-token value is a "Type name" field list that generates an
  // input intent (issue #2758). An explicit `intentType` always wins.
  final params = spec['params'];
  final paramsStr = params is String ? params.trim() : null;
  final paramsIsBareType =
      paramsStr != null && !paramsStr.contains(RegExp(r'\s'));
  final explicitIntent = _trimmed(spec['intentType']);
  String? inputIntentName;
  List<({String name, String type})>? inputIntentFields;
  final String intentType;
  if (explicitIntent != null) {
    intentType = explicitIntent;
  } else if (paramsIsBareType) {
    intentType = paramsStr;
  } else if (paramsStr != null) {
    // Field form: "Type name" pairs -> a generated input intent class.
    final tokens = paramsStr
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    if (tokens.length.isOdd) {
      throw CliUsageException(
        'usecase "${step.label}" has --params "$paramsStr", which is not a '
        'type or a "Type name" field list; give a type or an even number of '
        '"Type name" pairs',
      );
    }
    inputIntentName = '${_trimmed(spec['name']) ?? _requireTarget(step)}Intent';
    inputIntentFields = [
      for (var index = 0; index < tokens.length; index += 2)
        (name: tokens[index + 1], type: tokens[index]),
    ];
    intentType = inputIntentName;
  } else {
    intentType = 'Update$target';
  }
  // A step that names no dependencies keeps the legacy repository default,
  // but an EXPLICIT empty list means exactly that: a pure-CPU use case with no
  // injected port (#1304). Only a list opts out of the default: an absent key
  // and an explicit null both keep it, because `containsKey` cannot tell null
  // from a deliberate empty list.
  final resolvedDependencies =
      dependencies.isEmpty && spec['dependencies'] is! List
      ? ['${target}Repository']
      : dependencies;
  if (!durable && phases.isNotEmpty) {
    _checkEphemeralPhase(step, phases, kind, intentType, outputType);
  }
  final streaming = _streamingSpec(
    step,
    spec['streaming'],
    dependencies: resolvedDependencies,
  );
  final storeFreshness = _storeFreshnessSpec(
    step,
    spec['storeFreshness'],
    dependencies: resolvedDependencies,
  );
  final durableGuard = _durableGuardSpec(step, spec['durableGuard']);

  return UseCaseSpec(
    outputPath: _usecaseOutputPath(step, spec),
    testRoot: _useCasePath(step, spec, 'testRoot'),
    testRunner: _useCaseTestRunner(step, spec['testRunner']),
    bodyExtension: _useCaseBool(step, spec, 'bodyExtension'),
    name: _trimmed(spec['name']) ?? target,
    outputType: outputType,
    intentType: intentType,
    kind: kind,
    dependencies: resolvedDependencies,
    durable: durable,
    version: _useCaseVersion(step, spec['version']),
    identityFields: identityFields,
    phases: phases,
    streaming: streaming,
    durableGuard: durableGuard,
    storeFreshness: storeFreshness,
    shell: _useCaseShell(step, spec['shell']),
    inputIntentName: inputIntentName,
    inputIntentFields: inputIntentFields,
  );
}
