/// Naming rules for generated Zuraffa v8 outputs.
///
/// A generator names the file it writes after the type it emits, in the
/// framework's `snake_case` file convention (`UserRepository` ->
/// `user_repository`). The conversion is total and deterministic: the same
/// input always yields the same stem, with no locale or hash-order dependence.
///
/// The `UseCase` suffix is the one type-name suffix the framework *adds*, so
/// its rule lives here too: every emitter and spec that resolves a use-case
/// class name or durable task name goes through [useCaseClassName] /
/// [useCaseTaskName]. A name that already carries the suffix is passed through
/// unchanged, which is what keeps a `make usecase:UpdateProductUseCase` step
/// from emitting `UpdateProductUseCaseUseCase` (zuraffa_codegen#171).
library;

/// Converts a PascalCase (or already `snake_case`) name to its `snake_case`
/// file stem.
///
/// An uppercase letter that follows a lowercase letter or digit starts a new
/// word (`RemoteUser` -> `remote_user`); an acronym run keeps its trailing
/// capital when a new word follows (`InMemory` -> `in_memory`).
String snakeCase(String input) {
  final boundary = input.replaceAllMapped(
    RegExp(r'([a-z0-9])([A-Z])'),
    (match) => '${match[1]}_${match[2]}',
  );
  final acronym = boundary.replaceAllMapped(
    RegExp(r'([A-Z]+)([A-Z][a-z])'),
    (match) => '${match[1]}_${match[2]}',
  );
  return acronym.toLowerCase();
}

/// The private field name one injected dependency type is stored under:
/// `InventoryService` -> `_inventoryService`.
///
/// Shared by the use-case factory that declares the field and the durable DDA
/// plugin that emits a call through it, so the two can never disagree.
String dependencyFieldName(String typeName) =>
    '_${typeName[0].toLowerCase()}${typeName.substring(1)}';

/// The `UseCase` suffix the framework appends to a use-case type name.
const String _useCaseSuffix = 'UseCase';

/// Resolves the name of a generated use-case class: [name] with **one**
/// trailing `UseCase`.
///
/// The rule is idempotent — a name that already ends in the suffix is returned
/// unchanged — so a spec may be written with or without it and both feed the
/// same class name. `Product` -> `ProductUseCase`, `ProductUseCase` ->
/// `ProductUseCase`, never `ProductUseCaseUseCase`.
String useCaseClassName(String name) {
  final trimmed = name.trim();
  return trimmed.endsWith(_useCaseSuffix) ? trimmed : '$trimmed$_useCaseSuffix';
}

/// Resolves the durable task name behind [name]: the class name without its
/// `UseCase` suffix.
///
/// This is the `ZfaTask.name` and the `register<TaskName>DurableTask` infix, so
/// a bare and an already-suffixed spelling of the same use case resume under
/// the **same** task id. A name that is nothing but `UseCase` keeps its own
/// spelling rather than collapsing to an empty task name.
String useCaseTaskName(String name) {
  final trimmed = name.trim();
  if (trimmed.endsWith(_useCaseSuffix) &&
      trimmed.length > _useCaseSuffix.length) {
    return trimmed.substring(0, trimmed.length - _useCaseSuffix.length);
  }
  return trimmed;
}

/// The consumer-owned body function a use case with an extension point
/// delegates to: `VerifyReceipt` -> `verifyReceiptBody`.
///
/// The function is declared in the `<stem>.body.dart` part beside the
/// generator-owned use case library, so the consumer writes the body once and
/// regeneration never touches it (zuraffa_codegen#1249).
String useCaseBodyFunctionName(String name) {
  final task = useCaseTaskName(name);
  if (task.isEmpty) return 'body';
  return '${task[0].toLowerCase()}${task.substring(1)}Body';
}
