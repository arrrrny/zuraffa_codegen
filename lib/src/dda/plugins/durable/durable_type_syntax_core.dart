part of 'durable_type_syntax.dart';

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
    this.phaseWrapper,
    this.decodeInitialInput,
    this.encodeInitialInput,
    this.decodeFinalOutput,
  });

  final String name;
  final int version;
  final List<String> identityFields;
  final List<DurablePhase> phases;
  final DurableInvocation? retryPolicy;

  /// The custom decoder for the persisted initial input wire (`ZfaTaskRegistry`
  /// hydration), or null for `<InputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeInitialInput;

  /// The custom encoder for the initial input (`ZfaTask.encodeInitialInput`),
  /// or null for `value.toWire()`.
  final DurableCodec? encodeInitialInput;

  /// The custom decoder for the final output checkpoint
  /// (`ZfaTask.decodeFinalOutput`), or null for
  /// `<OutputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeFinalOutput;

  /// A public generic function in the annotated library the emitter wraps
  /// every phase's execute closure with, or null for none (issue #1760).
  ///
  /// The function must be generic over the phase's input and output types (two
  /// type parameters, the phase input and the phase output), taking the inner
  /// execute closure (a function from the phase input and phase runtime to a
  /// Future result) plus the phase scope, and returning a Future result, so
  /// the emitter can instantiate it per phase and the generated closure
  /// matches the kernel's execute context. It is how a consumer injects
  /// cross-cutting phase behavior (the ScrapeRun tracker) without a hand-built
  /// `ZfaTask` literal.
  final String? phaseWrapper;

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

/// The `retryPolicy:` invocation of a durable task, re-emitted verbatim.
///
/// Only a `ZfaTaskRetryPolicy(...)` invocation is accepted: the policy is
/// read from the task declaration and handed to the runner, never
/// reconstructed from loose fields. An argument the scanner could not decode
/// is refused instead of dropped, so a declared policy never silently
/// disappears from the generated task.
DurableInvocation? readRetryPolicy(String task, Object? value) {
  if (value is! DecoratorInvocation || value.name != 'ZfaTaskRetryPolicy') {
    throw ZfaMisuseError(
      'durable task "$task" declares retryPolicy: $value, which is not a '
      'ZfaTaskRetryPolicy invocation',
      fixHint:
          'declare it as retryPolicy: ZfaTaskRetryPolicy(maxAttempts: 3, '
          'backoff: retryBackoff) or ZfaTaskRetryPolicy.noRetry()',
    );
  }
  return _invocation(task, value, path: 'retryPolicy');
}

/// The type names a nested invocation may name without an import of its
/// own: `dart:core` is implicitly imported in every generated library, so
/// `Duration(...)` resolves there while any other type would need a
/// provenance the re-emission does not carry.
const Set<String> _coreInvocationTypes = <String>{
  'Duration',
  'DateTime',
  'Uri',
  'BigInt',
  'RegExp',
};

/// Converts one scanned argument into the factory's re-emittable shape.
///
/// Fail-closed on what the generated library could not resolve: a private
/// identifier is library-private to its declaration and no import makes it
/// visible from the generated library, and a nested invocation of a
/// non-`dart:core` type would be emitted without its import. Both are
/// refused here instead of written into uncompilable output.
Object? _convertArgument(String task, Object? value, {required String path}) =>
    switch (value) {
      DecoratorIdentifier(:final name) when name.startsWith('_') =>
        throw ZfaMisuseError(
          'durable task "$task" declares $path as the private identifier '
          '"$name"',
          fixHint:
              'reference a public top-level in the task declaration library '
              '(a private name is never visible from the generated library)',
        ),
      DecoratorIdentifier(:final name) => DurableIdentifier(name),
      DecoratorInvocation(:final name)
          when !_coreInvocationTypes.contains(name) =>
        throw ZfaMisuseError(
          'durable task "$task" declares $path as a nested $name(...) '
          'invocation',
          fixHint:
              'use a literal or a dart:core invocation '
              '(${_coreInvocationTypes.join(', ')}); the generated library '
              'carries no import for $name',
        ),
      DecoratorInvocation invocation => _invocation(
        task,
        invocation,
        path: path,
      ),
      List<Object?> elements => <Object?>[
        for (var index = 0; index < elements.length; index++)
          _convertArgument(task, elements[index], path: '$path[$index]'),
      ],
      _ => value,
    };

/// Converts one scanned invocation into the factory's re-emittable shape.
DurableInvocation _invocation(
  String task,
  DecoratorInvocation invocation, {
  required String path,
}) {
  final arguments = <String, Object?>{};
  for (final entry in invocation.arguments.entries) {
    if (entry.key == DecoratorAnnotation.positionalKey) {
      throw ZfaMisuseError(
        'durable task "$task" declares a positional argument in $path',
        fixHint: 'pass every ${invocation.name} argument by name',
      );
    }
    final value = entry.value;
    if (value == null) {
      throw ZfaMisuseError(
        'durable task "$task" declares $path.${entry.key} as an expression '
        'the generator cannot re-emit',
        fixHint:
            'use a literal, a Duration(...) invocation or an identifier '
            '(omit an argument you mean to leave null)',
      );
    }
    arguments[entry.key] = _convertArgument(
      task,
      value,
      path: '$path.${entry.key}',
    );
  }
  return DurableInvocation(
    type: invocation.name,
    constructor: invocation.constructor,
    arguments: arguments,
  );
}
