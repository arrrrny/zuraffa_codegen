/// Declarative specifications for emitting standard and durable use cases.
library;

import 'package:meta/meta.dart';

import '../../../proof/proof_diagnostic.dart';
import '../shared/naming.dart';
import 'usecase_template_specs.dart';

/// Constructor-injected abstract repository or service dependency for a
/// generated use case.
@immutable
final class UseCaseDependencySpec {
  /// Creates a dependency of [type] exposed as [name].
  const UseCaseDependencySpec({required this.type, required this.name});

  /// The dependency's interface type (`*Repository` / `*Service`).
  final String type;

  /// The constructor parameter and field name.
  final String name;
}

/// Specification for a single checkpointed phase inside a durable use case.
///
/// Every `*Expression` is the *body* of a one-parameter closure: the emitter
/// wraps a plain expression in `(wire) => …` / `(value) => …`, and passes a
/// string that already contains `=>` through verbatim.
@immutable
final class DurablePhaseSpec {
  /// Creates one phase description.
  const DurablePhaseSpec({
    required this.name,
    required this.inputType,
    required this.outputType,
    required this.executeExpression,
    this.decodeInputExpression,
    this.encodeInputExpression,
    this.decodeOutputExpression,
    this.encodeOutputExpression,
  });

  /// The phase name recorded in every checkpoint.
  final String name;

  /// The wire-decodable input type of this phase.
  final String inputType;

  /// The wire-encodable output type of this phase.
  final String outputType;

  /// The `execute` closure: `(phaseInput, runtime) => Future<Result<…>>`.
  ///
  /// Unlike the codec expressions this one is always a full closure, because
  /// it takes two parameters the caller names.
  final String executeExpression;

  /// Overrides the default `<inputType>.fromWire(wire, mode: strict)`.
  final String? decodeInputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeInputExpression;

  /// Overrides the default `<outputType>.fromWire(wire, mode: strict)`.
  final String? decodeOutputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeOutputExpression;
}

/// Declarative specification for emitting a standard `ZfaUseCase` or durable
/// `ZfaDurableUseCase` + `register<TaskName>DurableTask` helper via
/// [UseCaseAstEmitter].
@immutable
final class UseCaseEmissionSpec {
  /// Creates a use case specification.
  const UseCaseEmissionSpec({
    required this.name,
    required this.inputType,
    required this.outputType,
    this.isDurable = false,
    this.taskVersion = 1,
    this.imports = const <String>[],
    this.dependencies = const <UseCaseDependencySpec>[],
    this.executeExpression,
    this.identityFields = const <String>[],
    this.identityExpression,
    this.phases = const <DurablePhaseSpec>[],
    this.registryHelperName,
    this.decodeInitialInputExpression,
    this.encodeInitialInputExpression,
    this.decodeFinalOutputExpression,
    this.streaming,
    this.durableGuard,
    this.storeFreshness,
  });

  /// The use case's base name; `UseCase` is appended when absent.
  final String name;

  /// The input model type.
  final String inputType;

  /// The output model type.
  final String outputType;

  /// Whether this is a durable use case (`ZfaDurableUseCase`).
  final bool isDurable;

  /// The durable task version, `>= 1`.
  final int taskVersion;

  /// Extra URIs the emitted library imports.
  final List<String> imports;

  /// Constructor-injected interface dependencies.
  final List<UseCaseDependencySpec> dependencies;

  /// The standard use case's `execute` body; required when not [isDurable].
  ///
  /// `ZfaUseCase.call` is the kernel's fixed template (cancellation checkpoint
  /// + `Result` wrapping), so a subclass implements `execute` only. This is an
  /// expression evaluating to `Future<O>` — or to `O`, which the emitter
  /// awaits — and the operation signals failure by throwing a typed
  /// `AppFailure`, which `call` converts into an `Err`.
  final String? executeExpression;

  /// Intent property names folded into `extractIdentity`, when no
  /// [identityExpression] is given. Required for a durable use case.
  final List<String> identityFields;

  /// A hand-written `extractIdentity` *body*, overriding [identityFields].
  ///
  /// Either a `Map<String, Object?>` expression over `input` (wrapped by the
  /// emitter) or a full closure containing `=>` (emitted verbatim).
  final String? identityExpression;

  /// The checkpointed phases of a durable use case.
  final List<DurablePhaseSpec> phases;

  /// Overrides the default `register<TaskName>DurableTask` helper name.
  final String? registryHelperName;

  /// Overrides the default `<inputType>.fromWire(wire, mode: strict)`.
  final String? decodeInitialInputExpression;

  /// Overrides the default `value.toWire()`.
  final String? encodeInitialInputExpression;

  /// Overrides the default `<outputType>.fromWire(wire, mode: strict)`.
  final String? decodeFinalOutputExpression;

  /// The pooled-stream template, when declared (zuraffa_codegen#1167).
  final UseCaseStreamingSpec? streaming;

  /// The WAL + idempotency guard template, when declared.
  final UseCaseDurableGuardSpec? durableGuard;

  /// The store-freshness template, when declared.
  final UseCaseStoreFreshnessSpec? storeFreshness;

  /// Resolved PascalCase use case class name (e.g. `OrderCheckoutUseCase`).
  ///
  /// Shares [useCaseClassName] with the `code_builder` factory, so a spec and a
  /// make step carrying the same spelling resolve the same class.
  String get resolvedClassName => useCaseClassName(name);

  /// Resolved PascalCase durable task name (e.g. `OrderCheckout`).
  String get resolvedTaskName => useCaseTaskName(name);

  /// Resolved top-level task registration helper name
  /// (e.g. `registerOrderCheckoutDurableTask`).
  String get resolvedRegistryHelperName {
    final explicit = registryHelperName?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    return 'register${resolvedTaskName}DurableTask';
  }
}

/// Thrown by [UseCaseAstEmitter.emit] and [UseCaseAstEmitter.buildLibrary]
/// when a [UseCaseEmissionSpec] violates a durable task identity invariant
/// (`ZFA009`). Structural misuse (empty name, an `*Impl` dependency, ...)
/// raises an [ArgumentError] instead.
///
/// Carries the same [ProofDiagnostic] the proof chain reports for the same
/// finding on a real file, so a generator refusal and a `zfa proof check`
/// failure render identically.
final class UseCaseEmissionException implements Exception {
  /// Creates the exception from its first [diagnostics].
  UseCaseEmissionException(List<ProofDiagnostic> diagnostics)
    : assert(diagnostics.isNotEmpty, 'diagnostics must not be empty'),
      code = diagnostics.first.code,
      message = diagnostics.first.message,
      fixHint = diagnostics.first.fixHint,
      diagnostics = List<ProofDiagnostic>.unmodifiable(diagnostics);

  /// The first diagnostic's rule code.
  final String code;

  /// The first diagnostic's message.
  final String message;

  /// The first diagnostic's `--> fix:` hint.
  final String fixHint;

  /// Every diagnostic, in report order.
  final List<ProofDiagnostic> diagnostics;

  @override
  String toString() => diagnostics
      .map((d) => '[${d.code}] ${d.message} ${d.fixHint}')
      .join('\n');
}
