/// The declared-task model the durable DDA plugin reads a
/// `@ZfaDurableTask` declaration into, plus the Dart type-syntax helpers it
/// splits type arguments with.
library;

import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';

/// The type arguments of the first `<...>` starting at [openIndex].
String typeArguments(String source, int openIndex) {
  var depth = 0;
  for (var index = openIndex; index < source.length; index++) {
    final char = source[index];
    if (char == '<') {
      depth++;
    } else if (char == '>') {
      depth--;
      if (depth == 0) return source.substring(openIndex + 1, index);
    }
  }
  throw StateError('unbalanced type arguments in "$source"');
}

/// Splits [source] on its top-level commas.
List<String> splitTopLevel(String source) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var index = 0; index < source.length; index++) {
    final char = source[index];
    if (char == '<' || char == '(' || char == '[' || char == '{') {
      depth++;
    } else if (char == '>' || char == ')' || char == ']' || char == '}') {
      depth--;
    } else if (char == ',' && depth == 0) {
      parts.add(source.substring(start, index));
      start = index + 1;
    }
  }
  parts.add(source.substring(start));
  return parts;
}

/// One validated `@ZfaDurableTask` declaration.
final class DeclaredTask {
  const DeclaredTask({
    required this.name,
    required this.version,
    required this.identityFields,
    required this.phases,
    this.retryPolicy,
    this.durableGuard,
  });

  final String name;
  final int version;
  final List<String> identityFields;
  final List<DurablePhase> phases;
  final DurableInvocation? retryPolicy;

  /// The WAL + idempotency guard a phase's metadata turned on, if any.
  ///
  /// It is task-scoped because the guard wraps every checkpointed phase of the
  /// emitted use case; a `@ZfaPhase` declaring it is the declaration site, not
  /// a per-phase scope.
  final UseCaseDurableGuardSpec? durableGuard;

  /// The task's input type: what its first phase consumes.
  String get inputType => phases.first.inputType;

  /// The task's output type: what its last phase commits.
  String get outputType => phases.last.outputType;
}
