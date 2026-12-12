import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'profile.zorphy.dart';

/// The spec `profile.zorphy.dart` is the real `zorphy build` output for: a
/// versioned `$Profile` with a `String` profileId, identified by `#profileId`,
/// written at `schemaVersion 2` and lifted through `migrateProfile` (#525).
///
/// The part was committed without this library beside it, so the fixture was a
/// `part of 'profile.dart'` nothing declared — 88 analyzer errors that made
/// every `dart analyze` run over `test/` red.
@ZorphyEntity(
  principalKey: #profileId,
  schemaVersion: 2,
  migrateWireName: #migrateProfile,
)
abstract class $Profile {
  String get profileId;
}

/// Lifts a persisted pre-v2 map to the current shape.
///
/// The fixture carries no field that moved, so the migration is a copy: what it
/// pins is that the emitted codec calls *this* seam, at *this* version.
Map<String, Object?> migrateProfile(
  Map<String, Object?> raw,
  int fromVersion,
) => Map<String, Object?>.of(raw);
