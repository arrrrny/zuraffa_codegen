/// The shared sync-factory type (issue #2298).
///
/// The sync emitter extensions attach to [SyncFactoryTarget] and the
/// [SyncFactory] orchestrator implements it, so the emitters depend on this
/// module instead of importing `sync_factory.dart` — which is what broke the
/// factory <-> emitters import cycle. Emitters import this file, never the
/// factory.
library;

/// The surface the sync emitter extensions attach to.
///
/// [SyncFactory] implements it; the emitter extensions are declared on it so
/// they resolve on `SyncFactory` receivers without the emitters importing the
/// factory.
abstract interface class SyncFactoryTarget {}
