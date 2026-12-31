/// Durable use-case descriptors and the renderers that re-emit their
/// constructor invocations as source.
library;

import 'package:analyzer/dart/ast/ast.dart' as ast;
import 'package:analyzer/dart/ast/visitor.dart' as astv;

import '../../ast/file_parser.dart';
import '../../errors/zfa_misuse_error.dart';
import '../patterns/repository_patterns.dart';
import 'durable_phase_call.dart';
export 'durable_phase_call.dart';

export 'durable_specs_invocation.dart';

typedef PhaseCall = ({DurablePhaseCall call, List<String> arguments});

/// One leading argument of a phase's capability call.
///
/// A plain expression is passed positionally in declaration order. A
/// [PhaseArgument.mapped] names the callee's parameter instead, so a generated
/// repository contract can order the argument by its real parameter list
/// rather than the operator's list order (zuraffa_codegen#947).
final class PhaseArgument {
  /// A positional expression with no declared target parameter.
  const PhaseArgument(this.expression) : parameter = null;

  /// An expression bound to the callee's named [parameter].
  const PhaseArgument.mapped({
    required this.expression,
    required this.parameter,
  });

  /// The Dart expression passed, evaluated in the phase scope.
  final String expression;

  /// The target parameter name, or `null` for a plain positional argument.
  final String? parameter;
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
    this.childMapWrapper,
    required this.childInputType,
    required this.childOutputType,
    this.concurrency = 1,
    this.partialFailures = false,
  });

  /// The task method returning `Map<String, ZfaTask<ChildInput, ChildOutput>>`.
  final String childMapMethod;

  /// The same-library wrapper generated for [childMapMethod] when it is
  /// private, so the generated use case can call it; null when the child map
  /// is public and called directly on the instance (issue #2213).
  final String? childMapWrapper;

  /// The child task's input type.
  final String childInputType;

  /// The child task's output type.
  final String childOutputType;

  /// The maximum number of children in flight at once.
  ///
  /// `1` keeps the historical sequential loop; a value above one runs the
  /// children through a `ZfaPool(concurrency)` window and still settles them
  /// in child-map order, so the result order never depends on completion
  /// order.
  final int concurrency;

  /// Whether a failing child is retained instead of aborting the phase.
  ///
  /// `false` (the default) is fail-fast: the first failure in child order ends
  /// the phase after every started child has settled, and no further child is
  /// admitted once the failure is seen. `true` completes the healthy siblings
  /// and hands the phase method both the committed outputs and the failures,
  /// so one bad child becomes an aggregate row instead of discarding the rest.
  final bool partialFailures;
}

/// One custom wire-codec hook a `@ZfaPhase` / `@ZfaDurableTask` declares.
///
/// [name] replaces the generated `<Type>.fromWire(...).getOrThrow()` /
/// `value.toWire()` default. A [receiver] is the injected declaration field a
/// `#method` annotation names: the call runs on that instance with the task
/// input prepended where the hook's context carries one. With no [receiver]
/// the annotation named a `'function'` top-level in the annotated library
/// (or [importUri]'s), called with the wire or value alone.
final class DurableCodec {
  /// Declares a codec hook named [name], optionally on the injected
  /// [receiver] field, or as the top-level function declared by [importUri].
  const DurableCodec(this.name, {this.receiver, this.importUri});

  /// The public function or method to call.
  final String name;

  /// The injected declaration field a method codec is called on, or null for
  /// a top-level function.
  final String? receiver;

  /// The library declaring a top-level function codec, or null when unknown.
  final String? importUri;

  /// Whether this codec is a method on the annotated declaration.
  bool get isMethod => receiver != null;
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
    this.compensatePendingMethod,
    this.arguments,
    this.passesTaskInput = false,
    this.call,
    this.memoized = false,
    this.fanOut,
    this.executeWrapper,
    this.compensateWrapper,
    this.compensatePendingWrapper,
    this.decodeInput,
    this.encodeInput,
    this.decodeOutput,
    this.encodeOutput,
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

  /// The capability method that reverses a FAILED attempt's partial effect.
  ///
  /// The kernel hands it the phase's pending input (the attempt never
  /// committed an output), so it is a different method from
  /// [compensateMethod], which reads the committed output.
  final String? compensatePendingMethod;

  /// The positional arguments the capability method takes before the
  /// convention's trailing argument, as Dart expressions in the phase scope
  /// (`stepInput`, `runtime`).
  ///
  /// When null they are resolved: a repository point read takes the durable
  /// task's single identity field (`stepInput.<field>`), every other call
  /// takes `stepInput`. A composite identity is ambiguous and fails closed,
  /// so the spec must name its arguments explicitly.
  ///
  /// Each entry is either a bare expression or a `{from, to}` mapping: the
  /// mapping names the callee's parameter, and a generated repository
  /// contract then orders the leading arguments by its own parameter list
  /// (zuraffa_codegen#947).
  final List<PhaseArgument>? arguments;

  /// Whether the phase method declares the ORIGINAL task input as an extra
  /// leading parameter between the chain input and the runtime (issue #1861):
  /// a method taking the chain input, then the original task input, then the
  /// runtime. The generated execute closure then threads the task input to
  /// that parameter — in the emitted scope the original input is the enclosing
  /// `input` of `_buildTask`, passed positionally after the chain input and
  /// before the runtime. Fan-out phases never set it; their signature is fixed
  /// by the child-map contract.
  final bool passesTaskInput;

  /// How [executeMethod] is invoked; null infers it from the dependency type.
  final DurablePhaseCall? call;

  /// Whether the phase result is memoized through the runtime.
  final bool memoized;

  /// The child-task seam, when this phase fans out.
  final DurableFanOut? fanOut;

  /// When non-null, the phase invokes this same-library wrapper function
  /// (declared in the annotated library) instead of calling [executeMethod] on
  /// [serviceField] directly. The wrapper receives the service as its first
  /// argument followed by the phase's leading arguments, exactly as the direct
  /// call would pass the leading arguments after the receiver. It is the safe
  /// shim for a private `@ZfaPhase` method: the generated library cannot reach
  /// a library-private member, so the call routes through a wrapper that lives
  /// in the annotated library (issue #1760).
  final String? executeWrapper;

  /// The wrapper for [compensateMethod], when that method is private.
  final String? compensateWrapper;

  /// The wrapper for [compensatePendingMethod], when that method is private.
  final String? compensatePendingWrapper;

  /// The decoder for this phase's committed input wire, or null for
  /// `<InputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeInput;

  /// The encoder for this phase's input value, or null for `value.toWire()`.
  final DurableCodec? encodeInput;

  /// The decoder for this phase's committed output wire, or null for
  /// `<OutputType>.fromWire(...).getOrThrow()`.
  final DurableCodec? decodeOutput;

  /// The encoder for this phase's output value, or null for `value.toWire()`.
  final DurableCodec? encodeOutput;

  /// Whether any of the four wire codecs is overridden by a custom hook.
  bool get hasCustomCodec =>
      decodeInput != null ||
      encodeInput != null ||
      decodeOutput != null ||
      encodeOutput != null;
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
  if (explicit != null) {
    return (
      call: call,
      arguments: _explicitArguments(
        phase,
        explicit,
        repository: repository,
        dependency: dependency ?? phase.serviceField,
      ),
    );
  }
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

/// Resolves an ephemeral (non-durable) phase call and returns its leading
/// arguments with every unqualified `stepInput` rewritten to [scopeInput]
/// (zuraffa_codegen#2285).
///
/// `stepInput` is `intent` in the first phase and the previous phase's
/// unwrapped output afterwards. Each argument is parsed with the `analyzer`
/// and only unqualified `SimpleIdentifier` nodes named `stepInput` are
/// replaced, so a string literal (`'stepInput'`), a property access
/// (`obj.stepInput`) and comments are preserved verbatim — the textual
/// `replaceAll` the two wired bodies shared corrupted all three.
({DurablePhaseCall call, List<String> leading}) resolveEphemeralPhaseCall(
  DurablePhase phase,
  Map<String, String> injected,
  String scopeInput,
) {
  final resolved = resolvedPhaseCall(phase, injected, const <String>[]);
  final leading = [
    for (final argument in resolved.arguments)
      _rewriteEphemeralStepInput(argument, scopeInput),
  ];
  return (call: resolved.call, leading: leading);
}

/// One replaced identifier's span [start, end) in [argument] coordinates.
class _ArgumentSpan {
  const _ArgumentSpan(this.start, this.end);

  final int start;
  final int end;
}

/// Rewrites the unqualified `stepInput` identifiers in [argument] to
/// [scopeInput], returning [argument] unchanged when it names none.
///
/// Parsing with the analyzer and splicing the identifier offsets keeps every
/// other byte — string literals, property accesses, comments, formatting —
/// intact (zuraffa_codegen#2285).
String _rewriteEphemeralStepInput(String argument, String scopeInput) {
  // Parse the argument as an initializer in a synthetic function so the
  // analyzer yields real identifiers with offsets; the wrapper prefix maps
  // those offsets back onto [argument]. The initializer form keeps map and
  // record literals unambiguous (a bare `{` would otherwise start a block).
  const prefix = 'void __zfaEphemeralArg(Object? __a) { final __v = ';
  final unit = FileParser.parseString('$prefix$argument; }');
  final spans = <_ArgumentSpan>[];
  unit.accept(_StepInputSpanCollector(spans, prefix.length));
  if (spans.isEmpty) return argument; // no-op: byte-identical output
  var result = argument;
  // Splice right-to-left so earlier offsets stay valid in [result].
  spans.sort((a, b) => b.start.compareTo(a.start));
  for (final span in spans) {
    result = result.replaceRange(span.start, span.end, scopeInput);
  }
  return result;
}

/// Collects the offset spans of unqualified `stepInput` identifiers, in
/// coordinates relative to the argument (the synthetic unit's argument starts
/// at [origin]).
class _StepInputSpanCollector extends astv.RecursiveAstVisitor<void> {
  _StepInputSpanCollector(this.spans, this.origin);

  final List<_ArgumentSpan> spans;
  final int origin;

  @override
  void visitSimpleIdentifier(ast.SimpleIdentifier node) {
    if (node.name == 'stepInput' && !_isFieldAccess(node)) {
      final start = node.offset - origin;
      spans.add(_ArgumentSpan(start, start + node.length));
    }
    super.visitSimpleIdentifier(node);
  }

  /// Whether [node] is the property being accessed (`obj.stepInput`) rather
  /// than the value the call passes — the value rewrites, the property
  /// preserves (zuraffa_codegen#2285).
  static bool _isFieldAccess(ast.SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is ast.PropertyAccess) {
      // `obj.stepInput`: the propertyName is the right/last segment.
      return identical(parent.propertyName, node);
    }
    if (parent is ast.PrefixedIdentifier) {
      // A two-part `left.right` access; the property is the right/last
      // segment (the later-offset child) and the base (the value) is the
      // left/earlier one. Compared by offset so the discriminator does not
      // depend on which child the analyzer names `identifier` vs `prefix`.
      final property = parent.prefix.offset > parent.identifier.offset
          ? parent.prefix
          : parent.identifier;
      return identical(property, node);
    }
    return false;
  }
}

/// Resolves a phase's explicitly named leading arguments.
///
/// Plain expressions keep their declaration order. A `{from, to}` mapping
/// names the callee's parameter, so for a method of the generated repository
/// contract the arguments are ordered by that contract and must cover it
/// exactly; any other callee keeps the declaration order, because its
/// parameter list is not known here (zuraffa_codegen#947).
List<String> _explicitArguments(
  DurablePhase phase,
  List<PhaseArgument> arguments, {
  required bool repository,
  required String dependency,
}) {
  final mapped = arguments.any((argument) => argument.parameter != null);
  final plain = arguments.any((argument) => argument.parameter == null);
  if (mapped && plain) {
    throw ZfaMisuseError(
      'phase "${phase.name}" mixes plain argument expressions with '
      '{from, to} mappings',
      fixHint: 'name every leading argument as {from, to}, or none',
    );
  }
  if (!mapped) return [for (final argument in arguments) argument.expression];
  final order = repository
      ? RepositoryPatterns.leadingParametersFor(phase.executeMethod)
      : null;
  if (order == null) {
    return [for (final argument in arguments) argument.expression];
  }
  final byParameter = <String, String>{};
  for (final argument in arguments) {
    final parameter = argument.parameter!;
    if (byParameter.containsKey(parameter)) {
      throw ZfaMisuseError(
        'phase "${phase.name}" maps parameter "$parameter" twice',
        fixHint: 'map each of ${order.join(', ')} exactly once',
      );
    }
    byParameter[parameter] = argument.expression;
  }
  final unknown = [
    for (final parameter in byParameter.keys)
      if (!order.contains(parameter)) parameter,
  ];
  if (unknown.isNotEmpty) {
    throw ZfaMisuseError(
      'phase "${phase.name}" maps parameter '
      '${unknown.map((parameter) => '"$parameter"').join(', ')}, which '
      '$dependency.${phase.executeMethod} does not declare',
      fixHint: 'map the contract parameters in order: ${order.join(', ')}',
    );
  }
  final missing = [
    for (final parameter in order)
      if (!byParameter.containsKey(parameter)) parameter,
  ];
  if (missing.isNotEmpty) {
    throw ZfaMisuseError(
      'phase "${phase.name}" leaves '
      '${missing.map((parameter) => '"$parameter"').join(', ')} unmapped on '
      '$dependency.${phase.executeMethod}',
      fixHint: 'map every contract parameter in order: ${order.join(', ')}',
    );
  }
  return [for (final parameter in order) byParameter[parameter]!];
}
