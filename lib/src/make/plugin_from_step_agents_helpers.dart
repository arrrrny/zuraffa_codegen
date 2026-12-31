part of 'plugin_from_step.dart';

/// Phase-argument helpers shared by the agent-spec emitters (issue #2330
/// module-size decomposition): the phase-call and phase-argument builders
/// that the durable-phase spec entry delegates to.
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
