part of 'plugin_from_step.dart';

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
