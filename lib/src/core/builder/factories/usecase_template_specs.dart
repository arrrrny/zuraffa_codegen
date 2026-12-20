/// Declarative template specifications for the recurring v8 use-case shapes
/// `zfa make usecase` generates (zuraffa_codegen#1167).
///
/// Three patterns kept being hand-written in real v8 apps: a pooled stream
/// with backpressure, a pre-call WAL + idempotency barrier, and a
/// store-freshness short-circuit with a patch commit. Each one is described
/// here as data, so the factory and the AST emitter render the same shape and
/// the CLI grammar only has to parse it.
library;

import 'package:meta/meta.dart';

import 'durable_specs.dart';

/// The backpressure decision a generated pooled stream declares.
///
/// Mirrors the kernel's three [StreamBackpressurePolicy] factories. The make
/// grammar also accepts the production names `buffer` (keeps the oldest
/// emissions, dropping arrivals) and `error` (fails on overflow).
enum UseCaseBackpressure {
  /// Evict the oldest buffered emission on overflow.
  dropOldest,

  /// Drop the arriving emission on overflow.
  dropLatest,

  /// Fail the stream with the typed interrupted failure on overflow.
  failOnOverflow,
}

/// The kernel factory that builds this policy.
extension UseCaseBackpressureFactory on UseCaseBackpressure {
  /// The `StreamBackpressurePolicy.<name>` factory to emit.
  String get factoryName => switch (this) {
    UseCaseBackpressure.dropOldest => 'dropOldest',
    UseCaseBackpressure.dropLatest => 'dropLatest',
    UseCaseBackpressure.failOnOverflow => 'failOnOverflow',
  };
}

/// The replay decision a durable guard hands the idempotency store.
enum UseCaseReplayPolicy {
  /// Another worker may take over an expired in-flight request.
  safe,

  /// An expired in-flight request is permanently crash-fenced.
  unsafe,
}

/// The kernel name of this replay decision.
extension UseCaseReplayPolicyName on UseCaseReplayPolicy {
  /// The `ZfaReplayPolicy.<name>` value to emit.
  String get kernelName => name;
}

/// Pooled-stream template options for a `kind: watch` use case.
///
/// The generated `execute` builds one `ZfaPool` for the fan-out, pipes the
/// source stream through the declared [backpressure] policy, and runs every
/// item of the source through [itemMethod] inside a pool slot, on a child
/// context, with the optional per-item timeout.
@immutable
final class UseCaseStreamingSpec {
  /// Creates a pooled-stream description.
  const UseCaseStreamingSpec({
    required this.serviceField,
    required this.sourceMethod,
    required this.itemMethod,
    this.call = DurablePhaseCall.requestIdContext,
    this.poolSize = 4,
    this.perItemTimeoutMs,
    this.backpressure = UseCaseBackpressure.dropOldest,
    this.capacity = 16,
  });

  /// The injected dependency field both methods are called on.
  final String serviceField;

  /// The method producing the source stream (`Stream<Item>`).
  final String sourceMethod;

  /// The method consuming one source item and answering
  /// `Future<Result<Output, AppFailure>>`.
  final String itemMethod;

  /// How both methods take their trailing context.
  final DurablePhaseCall call;

  /// Maximum concurrent slots the pool allocates.
  final int poolSize;

  /// Per-item timeout in milliseconds; null leaves the item call unbounded.
  final int? perItemTimeoutMs;

  /// What the stream does when the consumer cannot keep up.
  final UseCaseBackpressure backpressure;

  /// Emissions the backpressure policy may buffer.
  final int capacity;
}

/// Pre-call WAL + idempotency barrier options for a durable use case.
///
/// Every checkpointed phase's `execute` is wrapped: the phase input is
/// journaled with `ZfaWalJournal.appendWire` before the work runs, the work
/// itself goes through `ZfaIdempotencyStore.executeOnce`, and the journal
/// record is marked committed on success (or a terminal failure when
/// [commitOnTerminalFailure] is set).
@immutable
final class UseCaseDurableGuardSpec {
  /// Creates a durable-guard description.
  const UseCaseDurableGuardSpec({
    this.journalFirst = true,
    this.idempotencyKeyTemplate,
    this.replayPolicy = UseCaseReplayPolicy.unsafe,
    this.commitOnTerminalFailure = true,
  });

  /// Whether the WAL append runs before the idempotency barrier.
  final bool journalFirst;

  /// A Dart expression evaluated in the phase scope (`stepInput`, `runtime`)
  /// answering the idempotency request id; null uses
  /// `runtime.idempotencyKey()`.
  final String? idempotencyKeyTemplate;

  /// The replay decision an interrupted in-flight request gets.
  final UseCaseReplayPolicy replayPolicy;

  /// Whether a non-retryable failure also marks the journal record committed.
  final bool commitOnTerminalFailure;
}

/// Store-freshness template options for an ephemeral use case.
///
/// The generated `execute` reads [storeType] from `ZfaStore` first and
/// returns immediately while the cached row is within [freshnessWindow] of
/// now; otherwise it calls the refresh port and commits the refreshed value
/// back into the store as a patch (an upsert when the row is absent).
@immutable
final class UseCaseStoreFreshnessSpec {
  /// Creates a store-freshness description.
  const UseCaseStoreFreshnessSpec({
    required this.serviceField,
    required this.portMethod,
    required this.keyExpression,
    required this.freshnessWindow,
    this.call = DurablePhaseCall.requestIdContext,
    this.storeType,
    this.freshField = 'updatedAt',
  });

  /// The injected refresh-port dependency field.
  final String serviceField;

  /// The refresh method on [serviceField].
  final String portMethod;

  /// How the refresh method takes its trailing context.
  final DurablePhaseCall call;

  /// A Dart expression evaluated in `execute` (`intent`, `ctx`) answering the
  /// store key.
  final String keyExpression;

  /// How old a cached row may be and still be returned.
  final Duration freshnessWindow;

  /// The entity type the store holds; null means the use case output type.
  final String? storeType;

  /// The entity field carrying the row's write timestamp.
  final String freshField;
}
