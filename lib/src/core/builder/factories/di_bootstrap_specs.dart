/// The DI & bootstrap specification archetypes.
///
/// Split out of `di_bootstrap_factory.dart` (zuraffa_codegen#1012): a zorphy
/// spec library imports `zorphy_annotation` and nothing from `code_builder`,
/// so its regenerated part resolves zorphy's generic `Field<A, B>` instead of
/// colliding with code_builder's non-generic `Field`.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

// Prefixed: the spec's own `useCaseClassName` getter would shadow the
// same-named rule function inside this library.
import '../shared/naming.dart' as naming;

part 'di_bootstrap_specs.zorphy.dart';

/// One durable use case the emitted bootstrap instantiates and registers.
@immutable
@ZorphyValue()
class $DurableUseCaseBindingSpec {
  /// Creates a binding for the use case named [useCaseName].
  const $DurableUseCaseBindingSpec({
    required this.useCaseName,
    required this.fieldName,
    required this.importUri,
    this.constructorArgs = const <String, String>{},
  });

  /// The durable task name the registry hydrates by.
  ///
  /// Either spelling is accepted: a name that already carries the `UseCase`
  /// suffix is passed through [taskName] unchanged, so both
  /// `UpdateProduct` and `UpdateProductUseCase` bind the same class, helper and
  /// task id.
  final String useCaseName;

  /// The field and `initialize` parameter name for the use case instance.
  final String fieldName;

  /// The library declaring the use case class and its register helper.
  final String importUri;

  /// Extra named arguments forwarded to the use case constructor, keyed by
  /// parameter name and valued as a Dart expression over `initialize`'s
  /// external dependencies.
  final Map<String, String> constructorArgs;
}

/// The derived names a [DurableUseCaseBindingSpec] carries.
extension DurableUseCaseBindingNames on DurableUseCaseBindingSpec {
  /// The emitted class name: [useCaseName] with exactly one `UseCase` suffix.
  ///
  /// Shares the `naming.dart` rule (`useCaseClassName`) with the plugin
  /// and the `code_builder` factory, so a binding built from either spelling
  /// names the class the use-case library declares (zuraffa_codegen#171).
  String get useCaseClassName => naming.useCaseClassName(useCaseName);

  /// `register<taskName>DurableTask`, the helper the emitter declares.
  String get registerFunctionName =>
      'register${naming.useCaseTaskName(useCaseName)}DurableTask';

  /// The durable task name the registry hydrates by: [useCaseName] without its
  /// `UseCase` suffix, matching the `taskName` the generated use case declares.
  String get taskName => naming.useCaseTaskName(useCaseName);
}

/// One supervised intent the emitted bootstrap binds to the supervisor.
@immutable
@ZorphyValue()
class $SupervisedIntentBindingSpec {
  /// Creates a binding of [useCaseType] under [intentName].
  const $SupervisedIntentBindingSpec({
    required this.intentName,
    required this.intentType,
    required this.outputType,
    required this.useCaseParamName,
    required this.useCaseType,
    this.importUris = const <String>[],
  });

  /// The journal intent name recovery rehydrates by.
  final String intentName;

  /// The Zorphy intent type decoded from the journal wire.
  final String intentType;

  /// The use case's output type.
  final String outputType;

  /// The `initialize` parameter supplying the use case instance.
  final String useCaseParamName;

  /// The use case's static type.
  final String useCaseType;

  /// The libraries declaring [intentType] and [outputType].
  final List<String> importUris;
}

/// One reaction the emitted bootstrap registers on its reaction bus.
@immutable
@ZorphyValue()
class $ReactionBindingSpec {
  /// Creates a reaction binding.
  const $ReactionBindingSpec({
    required this.inputType,
    required this.outputType,
    required this.reactionId,
    required this.toIntent,
    required this.importUri,
    this.maxDepth,
    this.retryKey,
  });

  /// The consumed event or intent type (`I` in `onSuccess<I, O>`).
  final String inputType;

  /// The type the consumed hop produced (`O` in `onSuccess<I, O>`).
  final String outputType;

  /// The causal name of the hop.
  final String reactionId;

  /// The intent expression the reaction emits, over `event` and `outcome`.
  final String toIntent;

  /// The library declaring the reaction's types and intent.
  final String importUri;

  /// The reaction's own hop bound, or `null` for the bus default.
  final int? maxDepth;

  /// The expression making one attempt distinct, or `null` for intent identity.
  final String? retryKey;
}
