/// Dart's reserved words and built-in identifiers, in one table.
///
/// Both the package-name check (`zfa init`) and the emitted parameter-name
/// check (browser RPC) must refuse the same vocabulary; keeping two copies
/// let them drift (`Function` in one, `function`/`type` in the other). The
/// union is a superset for each caller, which is the safe direction: a name
/// refused that could have been emitted is a rename, a name emitted that
/// cannot is a compile error.
library;

/// The `dynamic` type keyword, shared by the emitter helpers that compare a
/// declared type name against it.
const String dynamicTypeName = 'dynamic';

/// Dart's reserved words and built-in identifiers.
const Set<String> dartReservedWords = {
  'Function',
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'of',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};
