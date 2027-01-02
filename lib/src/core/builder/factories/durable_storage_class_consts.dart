part of 'durable_storage_factory.dart';

// ---------------------------------------------------------------------------
// Split emission (issue #1871): the jsonl backend as a library root + part
// files. The helpers live here so the method groups stay reachable from one
// place; the public entry point is `DurableStorageFactory
// .emitJsonlDurableStorageFiles`.
// ---------------------------------------------------------------------------

/// The engine methods emitted into the `wal_and_idempotency` part: the WAL
/// append/replay/rewrite path and the ordered journal read. Everything else
/// in the engine set is a primitive the mixins call and therefore lives on
/// the shared base (`_jsonlHelpersMethodNames` is the complement).
const Set<String> _jsonlWalEngineMethodNames = <String>{
  '_append',
  '_replay',
  '_rewrite',
  '_journalOrdered',
};

/// The engine statics emitted as top-level functions (a mixin cannot hold
/// `static`, so the single-owner arbiter and the envelope/key helpers move
/// to library level).
const Set<String> _jsonlTopLevelStaticMethodNames = <String>{
  '_encodeEnvelope',
  'checkpointKey',
  '_acquireOwner',
  '_ownerClaimRetryAfter',
  '_ownerAnswers',
  '_releaseOwner',
};
