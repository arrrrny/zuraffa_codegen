part of 'port_fake_emitter.dart';

bool _isFuture(Reference reference) =>
    reference is TypeReference && reference.symbol == 'Future';

bool _isStream(Reference reference) =>
    reference is TypeReference && reference.symbol == 'Stream';

/// Whether [source] is exactly a `ZfaContext` (or `ZfaContext?`) at the top
/// level — not a wrapper around it.
///
/// `List<ZfaContext>` / `void Function(ZfaContext)` contain a `ZfaContext`
/// but are not one; treating them as the abort context emits a nonexistent
/// `x.abortFailure` (`undefined_getter`). Only a top-level `ZfaContext`
/// parameter may carry the abort guard.
bool _isZfaContextType(String source) {
  try {
    final reference = UseCasePatterns.typeReference(
      source,
      const <String, String>{},
    );
    return reference is TypeReference && reference.symbol == 'ZfaContext';
  } on ZfaMisuseError {
    return false;
  }
}

