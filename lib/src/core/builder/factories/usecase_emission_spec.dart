/// Declarative specifications for emitting standard and durable use cases.
library;

import 'package:code_builder/code_builder.dart';
import 'package:meta/meta.dart';

import '../../../proof/proof_diagnostic.dart';
import '../patterns/usecase_patterns.dart';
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
    this.coreVersion,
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

  /// The consumer's pinned `zuraffa_core` version, when known.
  ///
  /// From dev.68 the kernel umbrella re-exports the zorphy surface, so the
  /// emitter drops the redundant `zorphy_annotation` import
  /// (zuraffa_core#564).
  final String? coreVersion;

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

/// How the generated constructor exposes a [UseCaseShellField].
enum UseCaseFieldParameter {
  /// The field is not a constructor parameter (it has its own initializer).
  none,

  /// A required named parameter (`{required this.name}`).
  requiredNamed,

  /// An optional named parameter, defaulting to
  /// [UseCaseShellField.defaultValue].
  optionalNamed,

  /// A required positional parameter.
  positional,
}

/// One field the generated shell declares beyond its dependencies.
///
/// The shell is the generator-owned half of a body-extension use case: it
/// owns the class, its constructor and the members the consumer's public
/// surface needs, while the consumer-owned part owns the behavior. A field
/// here is how a shape declares what the class holds (a function-typed sink, a
/// public tuning knob, a static capacity) without the generator having to know
/// the shape.
@immutable
final class UseCaseShellField {
  /// Creates a shell field of [type] named [name].
  const UseCaseShellField({
    required this.name,
    required this.type,
    this.parameter = UseCaseFieldParameter.none,
    this.parameterName,
    this.defaultValue,
    this.initializer,
    this.isStatic = false,
    this.isConst = false,
  });

  /// The field name as declared in the class (`_sink`, `maxConcurrent`).
  final String name;

  /// The field's type as Dart source (`void Function(Event event)`, `int`).
  final String type;

  /// How the constructor exposes the field.
  final UseCaseFieldParameter parameter;

  /// The constructor parameter name; defaults to [name] without a leading `_`.
  final String? parameterName;

  /// The constructor parameter's default, as Dart source.
  final String? defaultValue;

  /// The field's own initializer, as Dart source.
  final String? initializer;

  /// Whether the field is static.
  final bool isStatic;

  /// Whether a static field is `const` (requires [initializer]).
  final bool isConst;

  /// The constructor parameter name for [name].
  String get resolvedParameterName =>
      parameterName ?? (name.startsWith('_') ? name.substring(1) : name);
}

/// One parameter of a [UseCaseEntrySpec].
@immutable
final class UseCaseShellParameter {
  /// Creates a parameter named [name] of [type].
  const UseCaseShellParameter({
    required this.name,
    required this.type,
    this.named = false,
    this.required = false,
    this.defaultValue,
  });

  /// The parameter name.
  final String name;

  /// The parameter's type as Dart source.
  final String type;

  /// Whether the parameter is named.
  final bool named;

  /// Whether a named parameter is `required`.
  final bool required;

  /// The default value, as Dart source.
  final String? defaultValue;
}

/// The entry point the generated shell declares instead of the archetype's
/// `execute(Intent, ZfaContext)`.
///
/// A plain consumer class (no Zfa archetype) has its own entry signature, e.g.
/// `call({required String receiptId, required ZfaContext context})`. The shell
/// declares it and delegates to the same consumer-owned body function the
/// archetype entry uses.
@immutable
final class UseCaseEntrySpec {
  /// Creates an entry named [name] returning [returnType].
  const UseCaseEntrySpec({
    this.name = 'execute',
    required this.returnType,
    this.parameters = const [],
    this.async = false,
  });

  /// The method name (`call`, `execute`).
  final String name;

  /// The return type as Dart source.
  final String returnType;

  /// The entry's parameters, in declaration order.
  final List<UseCaseShellParameter> parameters;

  /// Whether the entry is declared `async`.
  final bool async;
}

/// The consumer-owned surface the generated shell exposes.
///
/// Everything the shell must declare for a shape the archetype grammar cannot
/// express: extra imports and parts, types declared outside the consumer
/// package, extra fields, and an entry signature override. The behavior stays
/// in the consumer-owned `<stem>.body.dart` part, whose functions receive the
/// generated instance.
@immutable
final class UseCaseShellSpec {
  /// Creates a shell surface.
  const UseCaseShellSpec({
    this.imports = const [],
    this.parts = const [],
    this.typeImports = const {},
    this.fields = const [],
    this.entry,
  });

  /// Extra import URIs the shell declares.
  final List<String> imports;

  /// Extra part names the shell declares (`compare_offers.zorphy.dart`).
  final List<String> parts;

  /// Types declared outside the consumer package, mapped to their import URI
  /// (kernel types such as `ZfaWalJournal`).
  final Map<String, String> typeImports;

  /// Extra fields the shell declares.
  final List<UseCaseShellField> fields;

  /// The entry signature override, or `null` for the archetype's `execute`.
  final UseCaseEntrySpec? entry;
}

/// Emits the shell's declared surface as `code_builder` specs.
///
/// The shell is the generator-owned half of a body-extension use case, so the
/// emission of what it declares lives beside the declarations: the factory
/// composes them, it does not restate each shape.
extension UseCaseShellFieldEmission on UseCaseShellField {
  /// The field itself.
  Field toField({required Map<String, String> typeImports}) => Field((f) {
    f
      ..name = name
      ..type = UseCasePatterns.typeReference(type, typeImports);
    if (isStatic) {
      f.static = true;
      f.modifier = isConst ? FieldModifier.constant : FieldModifier.final$;
    } else {
      f.modifier = FieldModifier.final$;
    }
    final initializerCode = initializer;
    if (initializerCode != null) f.assignment = Code(initializerCode);
  });

  /// The constructor parameter this field is exposed by.
  Parameter toConstructorParameter({
    required Map<String, String> typeImports,
  }) => Parameter((p) {
    p.name = resolvedParameterName;
    if (parameter == UseCaseFieldParameter.requiredNamed) {
      p
        ..named = true
        ..required = true;
    } else if (parameter == UseCaseFieldParameter.optionalNamed) {
      p.named = true;
    }
    final defaultValueCode = defaultValue;
    if (defaultValueCode != null) p.defaultTo = Code(defaultValueCode);
    if (resolvedParameterName == name) {
      // `this.x` initializes the field itself; a type annotation beside it
      // would emit the invalid `int this.x`.
      p.toThis = true;
    } else {
      p.type = UseCasePatterns.typeReference(type, typeImports);
    }
  });
}

/// Emits one declared entry parameter.
extension UseCaseShellParameterEmission on UseCaseShellParameter {
  /// The parameter itself.
  Parameter toParameter({required Map<String, String> typeImports}) {
    // A qualified read: a bare `required` resolves to a deprecated top-level
    // helper reachable through code_builder's exports, never to this field.
    final UseCaseShellParameter parameter = this;
    return Parameter((p) {
      p
        ..name = parameter.name
        ..type = UseCasePatterns.typeReference(parameter.type, typeImports)
        ..named = parameter.named
        ..required = parameter.named && parameter.required;
      final defaultValueCode = parameter.defaultValue;
      if (defaultValueCode != null) p.defaultTo = Code(defaultValueCode);
    });
  }
}

/// Emits the entry override a shell declares instead of the archetype
/// `execute`.
///
/// The signature is the consumer's own (`call({receiptId, context})` on a
/// plain class), and its body delegates to the same consumer-owned function
/// the archetype entry uses, with the generated instance as first argument.
extension UseCaseEntryEmission on UseCaseEntrySpec {
  /// The entry method over the use case class named [className].
  Method toMethod({
    required String className,
    required Map<String, String> typeImports,
  }) {
    final delegate = useCaseBodyFunctionName(className);
    final arguments = [
      for (final parameter in parameters)
        parameter.named
            ? '${parameter.name}: ${parameter.name}'
            : parameter.name,
    ];
    return Method((b) {
      b
        ..name = name
        ..returns = UseCasePatterns.typeReference(returnType, typeImports)
        ..modifier = async ? MethodModifier.async : null
        ..body = Code(
          'return $delegate(this'
          '${arguments.isEmpty ? '' : ', ${arguments.join(', ')}'});',
        );
      for (final parameter in parameters) {
        final built = parameter.toParameter(typeImports: typeImports);
        if (parameter.named) {
          b.optionalParameters.add(built);
        } else {
          b.requiredParameters.add(built);
        }
      }
    });
  }
}
