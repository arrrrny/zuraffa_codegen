/// File-stem naming for generated Zuraffa v8 outputs.
///
/// A generator names the file it writes after the type it emits, in the
/// framework's `snake_case` file convention (`UserRepository` ->
/// `user_repository`). The conversion is total and deterministic: the same
/// input always yields the same stem, with no locale or hash-order dependence.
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
