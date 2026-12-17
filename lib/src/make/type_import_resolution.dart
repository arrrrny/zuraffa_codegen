/// The resolution of every type name one make spec references
/// (zuraffa_codegen#349).
///
/// The value half of the type resolver: what a resolution carries once the
/// analyzer walk is done. It lives beside the resolver, not inside it, so the
/// walk and the verdict stay separately testable.
library;

/// The resolution of every type name one make spec references.
final class TypeImportResolution {
  /// Creates a resolution from its verdicts.
  const TypeImportResolution({
    required this.imports,
    this.unresolved = const <String>[],
    this.ambiguous = const <String, List<String>>{},
  });

  /// A resolution with nothing requested and nothing to report.
  static const TypeImportResolution empty = TypeImportResolution(
    imports: <String, String>{},
  );

  /// Type name -> the one import URI whose library declares it.
  final Map<String, String> imports;

  /// Names no library of the consumer package declares, in request order.
  final List<String> unresolved;

  /// Names more than one library declares: name -> every declaring URI, sorted.
  final Map<String, List<String>> ambiguous;

  /// Every distinct import URI, sorted, so a caller emits each exactly once.
  List<String> get importUris => imports.values.toSet().toList()..sort();

  /// Whether every requested name resolved to exactly one library.
  bool get isComplete => unresolved.isEmpty && ambiguous.isEmpty;
}
