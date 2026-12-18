/// The zorphy value specifications the bootstrap factory plans from.
///
/// Split out of `di_bootstrap_factory.dart`: `package:code_builder` and
/// `package:zorphy_annotation` both export a `Field` — the former a
/// zero-parameter builder spec, the latter the two-parameter metadata row the
/// generator emits — so a single library that carried both could name
/// neither, and had to hide or prefix one of them (zuraffa_codegen#1012). A
/// zorphy spec library imports `zorphy_annotation` and nothing from
/// `code_builder`; this is that library.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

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

/// One reaction the emitted bootstrap registers on its [ZfaReactionBus].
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
