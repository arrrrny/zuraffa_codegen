/// Durable use-case descriptors and the renderers that re-emit their
/// constructor invocations as source.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';

typedef PhaseCall = ({DurablePhaseCall call, List<String> arguments});

/// How a generated phase invokes its service method.
enum DurablePhaseCall {
  /// `service.method(input, runtime.context)` — the shape of every generated
  /// repository contract, whose methods take the `ZfaContext` as their
  /// trailing positional parameter. A generated service contract has the same
  /// shape, but a `*Service` dependency may also be a hand-written phase
  /// service, so that phase names this convention explicitly.
  context,

  /// `service.method(input, requestId: runtime.idempotencyKey(),
  /// context: runtime.context)` — a hand-written phase service that
  /// participates in the kernel's exactly-once store itself.
  requestIdContext,

  /// `service.method(input, runtime)` — a declarative task method that
  /// already takes the phase runtime.
  phaseRuntime,
}

/// The child-task seam of one fan-out phase.
///
/// The named [childMapMethod] builds one `ZfaTask<ChildInput, ChildOutput>`
/// per key; the generated phase runs each through
/// `ZfaPhaseRuntime.childTask` and hands the committed outputs back to the
/// phase method.
final class DurableFanOut {
  /// Creates a fan-out descriptor.
  const DurableFanOut({
    required this.childMapMethod,
    required this.childInputType,
    required this.childOutputType,
  });

  /// The task method returning `Map<String, ZfaTask<ChildInput, ChildOutput>>`.
  final String childMapMethod;

  /// The child task's input type.
  final String childInputType;

  /// The child task's output type.
  final String childOutputType;
}

/// One checkpointed step of a durable use case.
///
/// [serviceField] is the constructor-injected dependency the phase calls;
/// [executeMethod] and [compensateMethod] are its capability methods. [call]
/// is the invocation convention: when it is null it is inferred from the
/// dependency type — a `*Repository` is called context-last (its generated
/// contract takes a trailing `ZfaContext`), every other dependency keeps the
/// [DurablePhaseCall.requestIdContext] convention.
final class DurablePhase {
  /// Creates one phase description.
  const DurablePhase({
    required this.name,
    required this.inputType,
    required this.outputType,
    required this.serviceField,
    required this.executeMethod,
    this.compensateMethod,
    this.arguments,
    this.call,
    this.memoized = false,
    this.fanOut,
  });

  /// The phase name recorded in every checkpoint.
  final String name;

  /// The wire-decodable input type of this phase.
  final String inputType;

  /// The wire-encodable output type of this phase.
  final String outputType;

  /// The injected field the phase delegates to.
  final String serviceField;

  /// The capability method that performs the effect.
  final String executeMethod;

  /// The capability method that reverses it, when the effect is compensatable.
  final String? compensateMethod;

  /// The positional arguments the capability method takes before the
  /// convention's trailing argument, as Dart expressions in the phase scope
  /// (`stepInput`, `runtime`).
  ///
  /// When null they are resolved: a repository point read takes the durable
  /// task's single identity field (`stepInput.<field>`), every other call
  /// takes `stepInput`. A composite identity is ambiguous and fails closed,
  /// so the spec must name its arguments explicitly.
  final List<String>? arguments;

  /// How [executeMethod] is invoked; null infers it from the dependency type.
  final DurablePhaseCall? call;

  /// Whether the phase result is memoized through the runtime.
  final bool memoized;

  /// The child-task seam, when this phase fans out.
  final DurableFanOut? fanOut;
}

/// Resolves one phase's call convention and leading arguments.
///
/// A `*Repository` dependency is called context-last: the contract
/// `zfa make repository` generates takes the `ZfaContext` as its trailing
/// positional parameter and knows no `requestId` (zuraffa_codegen#504). Every
/// other dependency keeps the requestId convention: a `*Service` name covers
/// both a generated capability contract and a hand-written phase service, so
/// the name cannot decide and the phase names `call: context` explicitly. A
/// point read addresses the entity by the durable task's single identity
/// field; a composite identity is ambiguous, so that phase must name its
/// arguments instead of being guessed.
PhaseCall resolvedPhaseCall(
  DurablePhase phase,
  Map<String, String> injected,
  List<String> identityFields,
) {
  final dependency = injected[phase.serviceField];
  final repository = dependency != null && dependency.endsWith('Repository');
  final call =
      phase.call ??
      (repository
          ? DurablePhaseCall.context
          : DurablePhaseCall.requestIdContext);
  final explicit = phase.arguments;
  if (explicit != null) return (call: call, arguments: explicit);
  if (repository &&
      (phase.executeMethod == 'getById' || phase.executeMethod == 'getByKey')) {
    if (phase.executeMethod == 'getByKey') {
      // The composite point read takes the `<Entity>Key` record typedef.
      // The record's shape is not known here, and `stepInput` is the task
      // input, not the key, so guessing would emit uncompilable code.
      throw ZfaMisuseError(
        'phase "${phase.name}" reads $dependency by key '
        '(getByKey), but the "<Entity>Key" record shape is not known here',
        fixHint: 'name the phase "arguments" explicitly, e.g. the key record',
      );
    }
    if (identityFields.length != 1) {
      throw ZfaMisuseError(
        'phase "${phase.name}" reads $dependency by id, but '
        '"${identityFields.join(', ')}" is not a single identity field',
        fixHint:
            'declare exactly one "identityFields" entry, or name the '
            'phase "arguments" explicitly',
      );
    }
    return (call: call, arguments: ['stepInput.${identityFields.single}']);
  }
  return (call: call, arguments: const ['stepInput']);
}

/// A constructor invocation a durable task declaration carries, re-emitted
/// into the generated task registration (`ZfaTaskRetryPolicy(...)`).
final class DurableInvocation {
  /// Creates an invocation of [type], optionally a named [constructor].
  const DurableInvocation({
    required this.type,
    this.constructor,
    this.arguments = const <String, Object?>{},
  });

  /// The invoked type's name.
  final String type;

  /// The named constructor, or null for the unnamed one.
  final String? constructor;

  /// Arguments by source name: literals, [DurableIdentifier]s or nested
  /// [DurableInvocation]s.
  final Map<String, Object?> arguments;
}

/// A bare identifier argument (a static function tear-off).
///
/// The name must be public: the generated library cannot resolve a private
/// name, so rendering one is refused rather than emitted.
final class DurableIdentifier {
  /// Names the referenced identifier.
  const DurableIdentifier(this.name);

  /// The identifier's source name.
  final String name;
}

/// The nested invocation types the retry-policy surface accepts: [Duration]
/// is the only `dart:core` type the policy's fields are typed for.
///
/// This is not an import-provenance limit: `dart:core` is implicitly imported
/// in the generated library, so `DateTime(...)` and the other core types
/// resolve there too. They are refused here because a policy argument like
/// `maxDelay` takes a [Duration], not because their import is missing.
const Set<String> _resolvableInvocationTypes = <String>{'Duration'};

/// Renders [invocation] back to source.
///
/// [root] names the outer type with its library so the emitter allocates that
/// import; a nested invocation (`Duration(...)`) must resolve by plain name.
String renderInvocation(
  String Function(Reference) a,
  DurableInvocation invocation, {
  Reference? root,
}) {
  if (root == null && !_resolvableInvocationTypes.contains(invocation.type)) {
    throw ZfaMisuseError(
      'cannot re-emit the nested ${invocation.type}(...) invocation: the '
      'retry-policy surface only takes Duration(...) here',
      fixHint: 'pass a Duration(...) for maxDelay, or omit the argument',
    );
  }
  final typeRef = root ?? refer(invocation.type);
  final target = invocation.constructor == null
      ? a(typeRef)
      : '${a(typeRef)}.${invocation.constructor}';
  final arguments = invocation.arguments.entries
      .map((entry) => '${entry.key}: ${renderArgument(a, entry.value)}')
      .join(', ');
  return '$target($arguments)';
}

/// Renders one argument value of a [DurableInvocation].
String renderArgument(String Function(Reference) a, Object? value) =>
    switch (value) {
      DurableInvocation() => renderInvocation(a, value),
      DurableIdentifier(:final name) => renderIdentifier(name),
      String() => '${literalString(value)}',
      // A list element renders as Dart source, not as `Object.toString()`:
      // `['a']` as `[a]` names an identifier instead of the string.
      List<Object?>() =>
        '[${value.map((element) => renderArgument(a, element)).join(', ')}]',
      _ => '$value',
    };

/// Renders a re-emitted identifier, refusing one the generated library can
/// never resolve.
///
/// The generated library imports the annotated library unprefixed, so a
/// public top-level declared there resolves. A private name does not: privacy
/// is per library, so no import makes `_retryBackoff` visible. A qualified
/// name is checked segment by segment, because `Retry._backoff` is exactly as
/// private as a bare `_backoff`.
String renderIdentifier(String name) {
  if (name.split('.').any((segment) => segment.startsWith('_'))) {
    throw ZfaMisuseError(
      'cannot re-emit the library-private identifier "$name": no import '
      'makes it visible from the generated library',
      fixHint:
          'reference a public top-level declared in the annotated library, '
          'or pass a dart:core literal instead',
    );
  }
  return name;
}
