part of 'plugin_from_step.dart';

final RegExp _dartIdentifier = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$');

/// The `@ZorphyMock` field hints a spec declares under `mocks`
/// (zuraffa_codegen#616).
///
/// The value is `{ "<field>": "<preset>" }` shorthand or
/// `{ "<field>": {"preset": …, "example": …} }`. A hint for a field the
/// archetype does not declare is a usage error: it would annotate nothing and
/// quietly leave the test unseeded.
Map<String, MockSeed> _mockSeeds(
  Object? raw,
  MakeStep step,
  List<PatternField> fields,
) {
  if (raw == null) return const {};
  if (raw is! Map) {
    throw CliUsageException(
      'spec for "${step.label}" has "mocks" that is not an object',
    );
  }
  final declared = {for (final field in fields) field.name};
  final seeds = <String, MockSeed>{};
  for (final entry in raw.entries) {
    final name = '${entry.key}';
    if (!declared.contains(name)) {
      throw CliUsageException(
        'spec for "${step.label}" declares a mock for "$name", which is not '
        'one of its fields (${declared.join(', ')})',
      );
    }
    final value = entry.value;
    if (value is String) {
      if (value.isEmpty) {
        throw CliUsageException(
          'spec for "${step.label}" declares an empty mock preset for "$name"',
        );
      }
      seeds[name] = MockSeed(preset: value);
      continue;
    }
    if (value is! Map) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" that is '
        '${value.runtimeType} (expected a preset name or an object with '
        '"preset"/"example")',
      );
    }
    final unknown = value.keys.where((k) => k != 'preset' && k != 'example');
    if (unknown.isNotEmpty) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" with unknown '
        '${unknown.length == 1 ? 'key' : 'keys'} '
        '${unknown.map((k) => '"$k"').join(', ')} '
        '(expected only "preset"/"example")',
      );
    }
    final preset = value['preset'];
    if (preset != null && preset is! String) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock "preset" for "$name" that is '
        '${preset.runtimeType} (expected a string)',
      );
    }
    if (preset is String && preset.isEmpty) {
      throw CliUsageException(
        'spec for "${step.label}" declares an empty mock preset for "$name"',
      );
    }
    final hasExample = value.containsKey('example');
    if (preset == null && !hasExample) {
      throw CliUsageException(
        'spec for "${step.label}" has a mock for "$name" with neither '
        '"preset" nor "example"',
      );
    }
    seeds[name] = MockSeed(
      preset: preset as String?,
      example: value['example'],
      hasExample: hasExample,
    );
  }
  return seeds;
}

/// [raw] as a nullable string, or exit `2`.
///
/// A JSON value that is neither a string nor null is a usage error: the raw
/// `as` cast used to throw an uncaught `TypeError` (exit 1) instead (#2172).
String? _optionalString(MakeStep step, String key, Object? raw) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'step "${step.label}" has $key that is not a string '
      '(${raw.runtimeType})',
    );
  }
  return raw;
}

/// [raw] as a nullable boolean, or exit `2`.
///
/// A JSON value that is neither a boolean nor null is a usage error, not an
/// uncaught `TypeError` (#2172).
bool? _optionalBool(MakeStep step, String key, Object? raw) {
  if (raw == null) return null;
  if (raw is! bool) {
    throw CliUsageException(
      'step "${step.label}" has $key that is not a boolean '
      '(${raw.runtimeType})',
    );
  }
  return raw;
}

/// [raw] as a positive-integer use-case version, or exit `2`.
///
/// Absent means the legacy default `1`; `0`, a negative, or a non-integer is a
/// usage error, so an invalid version never reaches the emitted use case
/// (#2172).
int _useCaseVersion(MakeStep step, Object? raw) {
  if (raw == null) return 1;
  if (raw is! int || raw < 1) {
    throw CliUsageException(
      'usecase "${step.label}" has "version" that is not a positive integer '
      '($raw)',
    );
  }
  return raw;
}

/// [raw] as a list, or an empty list when null, or exit `2`.
///
/// A non-null non-list is a usage error rather than the uncaught `TypeError`
/// the raw `as List` cast used to throw (#2172).
List<Object?> _listOrEmpty(MakeStep step, String key, Object? raw) {
  if (raw == null) return const <Object?>[];
  if (raw is! List) {
    throw CliUsageException('step "${step.label}" has $key that is not a list');
  }
  return raw;
}

/// The `@ZorphyIntent` command types a spec declares.
///
/// A field whose JSON type does not match its slot is a usage error, not an
/// uncaught `TypeError` (#2172). A null name is still skipped, as before.
List<IntentSpec> _intentsFrom(MakeStep step, Object? raw) {
  final intents = <IntentSpec>[];
  if (raw is! List) return intents;
  for (final item in raw) {
    if (item is! Map) continue;
    final name = _optionalString(step, 'intents[].name', item['name']);
    if (name == null) continue;
    intents.add(
      IntentSpec(
        name: name,
        fields: _fieldsFrom(item['fields']),
        replaySafe:
            _optionalBool(step, 'intents[].replaySafe', item['replaySafe']) ??
            false,
        intentName: _optionalString(
          step,
          'intents[].intentName',
          item['intentName'],
        ),
      ),
    );
  }
  return intents;
}

/// The agent-tool pack a `agent_tools:<PackName>` step declares.
///
/// The target is the pack class name; `tools` is a list of
/// `{name, description, arguments?, outputType?, replaySafe?}` maps. A pack
/// with no tools is a usage error the plugin's own `problems` reports (exit 2),
/// so the grammar does not duplicate that rule here.
AgentToolPackSpec _agentToolPack(MakeStep step) {
  final target = _requireTarget(step);
  final spec = _mergeDefaults(step);
  return AgentToolPackSpec(
    name: target,
    agent: _trimmed(spec['agent']) ?? target,
    description: _trimmed(spec['description']) ?? '',
    tools: [
      for (final raw in _listOrEmpty(step, 'tools', spec['tools']))
        if (raw is Map && raw['name'] is String)
          AgentToolSpec(
            name: raw['name'] as String,
            description:
                _optionalString(
                  step,
                  'tools[].description',
                  raw['description'],
                ) ??
                '',
            arguments: _fieldsFrom(raw['arguments']),
            outputType: _trimmed(raw['outputType']) ?? 'Object?',
            replaySafe:
                _optionalBool(step, 'tools[].replaySafe', raw['replaySafe']) ??
                false,
          ),
    ],
  );
}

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
  final intentType = _trimmed(spec['intentType']) ?? 'Update$target';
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
    outputPath: _useCasePath(step, spec, 'outputPath', requireDart: true),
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
  );
}

/// A path-shaped use-case option (`outputPath`, `testRoot`), or `null`.
///
/// The value is joined into a filesystem path, so it goes through the shared
/// package-relative validator; [requireDart] additionally demands the
/// `.dart` suffix of a library path (zuraffa_codegen#1249).
String? _useCasePath(
  MakeStep step,
  Map<String, Object?> spec,
  String key, {
  bool requireDart = false,
}) {
  final raw = spec[key];
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has $key that is not a string',
    );
  }
  final path = _relativePath(step, key, raw);
  if (requireDart && !path.endsWith('.dart')) {
    throw CliUsageException(
      'usecase "${step.label}" has $key "$path", which does not end with '
      '".dart"',
    );
  }
  return path;
}

/// The harness the paired test imports; absent means follow the package.
UseCaseTestRunner _useCaseTestRunner(MakeStep step, Object? raw) {
  if (raw == null) return UseCaseTestRunner.auto;
  if (raw is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-string testRunner '
      '(${raw.runtimeType})',
    );
  }
  return switch (raw.trim()) {
    'auto' => UseCaseTestRunner.auto,
    'dart' => UseCaseTestRunner.dart,
    'flutter' => UseCaseTestRunner.flutter,
    final unknown => throw CliUsageException(
      'usecase "${step.label}" has an unknown testRunner "$unknown": '
      'expected auto, dart or flutter',
    ),
  };
}

/// Rejects an ephemeral phase chain the wired `execute` body could not carry.
///
/// The ephemeral archetype has one `execute(Intent, ZfaContext)` and no
/// checkpoint graph. Its body is a sequential chain: phase 1 consumes the
/// intent, every later phase consumes the previous phase's output, and the
/// last one produces the use case output. The call convention must be one
/// the body can express without a phase runtime (zuraffa_codegen#574,
/// #1249).
void _checkEphemeralPhase(
  MakeStep step,
  List<DurablePhase> phases,
  UseCaseKind kind,
  String intentType,
  String outputType,
) {
  if (kind != UseCaseKind.use && kind != UseCaseKind.sync) {
    throw CliUsageException(
      'usecase "${step.label}" sets "durable": false with a phase, but '
      'kind "${kind.name}" is not "use" or "sync": only the async and '
      'synchronous archetypes can carry a port call',
    );
  }
  for (var index = 0; index < phases.length; index++) {
    final phase = phases[index];
    final expectedInput = index == 0
        ? intentType
        : phases[index - 1].outputType;
    if (phase.inputType != expectedInput) {
      throw CliUsageException(
        'usecase "${step.label}" has ephemeral phase ${index + 1} '
        '"${phase.name}" whose "inputType" (${phase.inputType}) is not '
        '${index == 0 ? 'the use case intentType' : 'the previous phase outputType'} '
        '($expectedInput)',
      );
    }
    if (phase.call == DurablePhaseCall.phaseRuntime) {
      throw CliUsageException(
        'usecase "${step.label}" has an ephemeral phase "${phase.name}" with '
        '"call": "phaseRuntime", which needs the durable runtime; '
        'use ${DurablePhaseCall.ephemeralHint}',
      );
    }
  }
  if (phases.last.outputType != outputType) {
    throw CliUsageException(
      'usecase "${step.label}" has a last ephemeral phase whose "outputType" '
      '(${phases.last.outputType}) is not the use case outputType '
      '($outputType)',
    );
  }
}

/// Maps one `phases[]` entry, rejecting an incomplete phase by name.
DurablePhase _durablePhase(Map<Object?, Object?> raw, MakeStep step) {
  final name = raw['name'];
  final inputType = raw['inputType'];
  final outputType = raw['outputType'];
  final serviceField = raw['serviceField'];
  final executeMethod = raw['executeMethod'];
  if (name is! String ||
      inputType is! String ||
      outputType is! String ||
      serviceField is! String ||
      executeMethod is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has a phase missing one of '
      'name/inputType/outputType/serviceField/executeMethod',
    );
  }
  final compensate = raw['compensateMethod'];
  return DurablePhase(
    name: name.trim(),
    inputType: inputType.trim(),
    outputType: outputType.trim(),
    serviceField: serviceField.trim(),
    executeMethod: executeMethod.trim(),
    compensateMethod: compensate is String ? compensate.trim() : null,
    arguments: _phaseArguments(raw['arguments'], step),
    call: _phaseCall(raw['call'], step),
  );
}

/// Maps one `phases[]` `arguments` entry: the leading positional arguments the
/// capability method takes, as Dart expressions in the phase scope.
///
/// An entry is either a bare expression string or a `{from, to}` mapping that
/// binds the expression to the callee's parameter name (zuraffa_codegen#947).
/// An empty list is the intentional "no leading arguments" case (a capability
/// method that takes only the trailing context), distinct from an absent
/// entry, which leaves the arguments to be inferred.
List<PhaseArgument>? _phaseArguments(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! List) {
    throw CliUsageException(
      'usecase "${step.label}" has a phase "arguments" that is not a '
      'list of Dart expressions or {from, to} mappings',
    );
  }
  final arguments = <PhaseArgument>[];
  for (final argument in raw) {
    if (argument is String) {
      final expression = argument.trim();
      if (expression.isEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase "arguments" entry that is an '
          'empty Dart expression',
        );
      }
      arguments.add(PhaseArgument(expression));
      continue;
    }
    if (argument is Map) {
      final unknown = [
        for (final key in argument.keys)
          if (key != 'from' && key != 'to') key,
      ];
      if (unknown.isNotEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase argument mapping with unknown '
          '${unknown.length == 1 ? 'key' : 'keys'} '
          '${unknown.map((key) => '"$key"').join(', ')} '
          '(expected only "from"/"to")',
        );
      }
      final from = argument['from'];
      final to = argument['to'];
      if (from is! String ||
          from.trim().isEmpty ||
          to is! String ||
          to.trim().isEmpty) {
        throw CliUsageException(
          'usecase "${step.label}" has a phase argument mapping that needs a '
          'non-empty "from" expression and "to" parameter name',
        );
      }
      arguments.add(
        PhaseArgument.mapped(expression: from.trim(), parameter: to.trim()),
      );
      continue;
    }
    throw CliUsageException(
      'usecase "${step.label}" has a phase "arguments" entry of '
      '${argument.runtimeType}: expected a Dart expression or a '
      '{from, to} mapping',
    );
  }
  return arguments;
}

/// Maps one `phases[]` `call` entry; absent means infer it from the dependency.
DurablePhaseCall? _phaseCall(Object? raw, MakeStep step) {
  if (raw == null) return null;
  if (raw is! String) {
    throw CliUsageException(
      'usecase "${step.label}" has a non-string phase "call" '
      '(${raw.runtimeType})',
    );
  }
  return switch (raw.trim()) {
    'context' => DurablePhaseCall.context,
    'namedContext' => DurablePhaseCall.namedContext,
    'requestIdContext' => DurablePhaseCall.requestIdContext,
    'phaseRuntime' => DurablePhaseCall.phaseRuntime,
    final unknown => throw CliUsageException(
      'usecase "${step.label}" has an unknown phase "call" "$unknown": '
      'expected ${DurablePhaseCall.grammarHint}',
    ),
  };
}

/// The type a synthesized dependency step should be built for.
///
/// Target propagation is deliberately **type-aware, not blind**: a
/// `usecase:UpdateProduct` step consumes the entity named by its own
/// `outputType`, which is usually *not* the use case's target. Blindly
/// forwarding `UpdateProduct` would make the closure emit an entity called
/// `UpdateProduct` — a footgun that looks like it worked.
///
/// There is no verb-stripping heuristic here on purpose: an operator who names
/// a use case after its command passes `--spec '{"outputType":"Product"}'`, and
/// the closure diagnostic always states which target it synthesized.
