/// Durable phase call conventions — how a generated phase invokes its service.
library;

/// How a generated phase invokes its service method.
enum DurablePhaseCall {
  /// `service.method(input, runtime.context)` — the shape of every generated
  /// repository contract, whose methods take the `ZfaContext` as their
  /// trailing positional parameter. A generated service contract has the same
  /// shape, but a `*Service` dependency may also be a hand-written phase
  /// service, so that phase names this convention explicitly.
  context,

  /// `service.method(input, requestId: runtime.idempotencyKey(),
  /// context: runtime.context)` — a hand-written phase service that
  /// participates in the kernel's exactly-once store itself.
  requestIdContext,

  /// `service.method(input, context: context)` — a hand-written port that
  /// takes the `ZfaContext` as a NAMED `context:` parameter instead of the
  /// trailing positional argument the generated contracts use
  /// (zuraffa_codegen#1304).
  namedContext,

  /// `service.method(input, runtime)` — a declarative task method that
  /// already takes the phase runtime.
  phaseRuntime;

  /// The conventions an ephemeral tail accepts, spelled for diagnostics.
  ///
  /// Every hint that lists the accepted `"call"` values reads this (or
  /// [grammarHint]) so a new convention cannot leave a stale message behind
  /// (zuraffa_codegen#1304).
  static String get ephemeralHint => _phrase([
    for (final call in values)
      if (call != phaseRuntime) call.name,
  ]);

  /// Every convention the make grammar accepts, spelled for diagnostics.
  static String get grammarHint =>
      _phrase([for (final call in values) call.name]);

  static String _phrase(Iterable<String> names) {
    final list = [for (final name in names) '"$name"'];
    if (list.length < 2) return list.join();
    return '${list.sublist(0, list.length - 1).join(', ')} or ${list.last}';
  }
}
