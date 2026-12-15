/// The descriptor types of the `entity` plugin.
///
/// Split out of `entity_plugin.dart` (module-size ceiling): a spec is what a
/// caller builds and what the plugin reads, so it stays a separate, testable
/// module from the emitter that consumes it.
library;

import '../../core/ast/entity_field_resolver.dart' show ZorphyArchetype;
import '../../core/builder/patterns/common_patterns.dart';
import '../../core/builder/shared/naming.dart';

/// One `@ZorphyIntent` command type declared alongside an entity.
class IntentSpec {
  /// The intent class name.
  final String name;

  /// The intent's fields.
  final List<PatternField> fields;

  /// Whether replaying this intent is side-effect-safe.
  ///
  /// Emitted verbatim as `@ZorphyIntent(replaySafe: <value>)` — zorphy 3.x
  /// declares `replaySafe` required with no default, so the spec must decide it
  /// (issue #122). Defaults to `false`: a command is a mutation, so replaying
  /// it is not assumed safe.
  final bool replaySafe;

  /// The intent's DECLARED wire/identity name, emitted as `name: '<value>'`.
  ///
  /// `null` keeps zorphy's default (the generated class name). A declared name
  /// is the durable identity a replayed intent persists, so renaming the class
  /// does not invalidate stored intents (zorphy#844, issue #633).
  final String? intentName;

  /// Creates an intent spec.
  const IntentSpec({
    required this.name,
    required this.fields,
    this.replaySafe = false,
    this.intentName,
  });
}

/// One `@ZorphyMock` field hint (zuraffa_codegen#616).
///
/// Zorphy's mock seeder cannot produce a value for every field type, and its
/// documented remedy is a `@ZorphyMock` annotation on the field: a [preset]
/// name from `ZorphyMockPresets` (`email`, `uuid`, `price`, `url`) or a literal
/// [example]. [hasExample] distinguishes `example: null` from "no example":
/// `null` is a meaningful seed for a nullable field, and JSON cannot otherwise
/// tell the two apart.
class MockSeed {
  /// Creates a mock seed with an optional [preset] and/or [example].
  const MockSeed({this.preset, this.example, this.hasExample = false});

  /// A named seed preset (e.g. `email`), or `null`.
  final String? preset;

  /// A literal example value used verbatim, when [hasExample] is true.
  final Object? example;

  /// Whether [example] is present (so `null` is a seed, not an absence).
  final bool hasExample;
}

/// One Zorphy archetype to emit.
///
/// A hierarchy is expressed as several specs sharing a [path]: the root names
/// its [explicitSubTypes] and [discriminator], and each branch declares the
/// [implementsType] it extends. [archetype] picks the annotation
/// (`@ZorphyEntity` by default, `@ZorphyValue` for a polymorphic value
/// hierarchy), so one emitter covers the whole v3 archetype family instead of
/// only `@ZorphyEntity`.
class EntitySpec {
  /// The archetype class name, without the `$` prefix (e.g. `'UiNode'`).
  final String name;

  /// The principal-key field names, in declaration order.
  ///
  /// One name becomes `#<name>`; several become the composite-key list
  /// `[#a, #b]` zorphy supports for an entity whose identity spans fields
  /// (issue #537). Only emitted for [ZorphyArchetype.entity]; a value
  /// archetype has no identity, so it is omitted there even when supplied.
  final List<String>? principalKey;

  /// The archetype's fields.
  final List<PatternField> fields;

  /// The command types declared with the entity.
  final List<IntentSpec> intents;

  /// Which v3 archetype annotation the class carries.
  final ZorphyArchetype archetype;

  /// The caller-chosen output path, or `null` for the legacy entity path.
  ///
  /// A hierarchy is one library: a branch is emitted at its ROOT's resolved
  /// path, so a branch's own path never splits `implements $Parent` or
  /// `explicitSubTypes: [$Child]` across compilation units.
  final String? path;

  /// The wire discriminator field, emitted when non-null.
  final String? discriminator;

  /// Subtype names the generator cannot infer, emitted as `$<name>` literals.
  final List<String> explicitSubTypes;

  /// The parent archetype this class `implements`, without the `$` prefix.
  final String? implementsType;

  /// Whether replaying this archetype is side-effect-safe.
  ///
  /// Used only by [ZorphyArchetype.intent] — zorphy requires the argument
  /// there and has no default. [IntentSpec] carries the same decision for the
  /// command types emitted alongside an entity.
  final bool replaySafe;

  /// The intent's DECLARED wire/identity name, emitted as `name: '<value>'`.
  ///
  /// Used only by [ZorphyArchetype.intent]. `null` keeps zorphy's default (the
  /// generated class name); a declared name is the durable identity a replayed
  /// intent persists (zorphy#844, issue #633).
  final String? intentName;

  /// Extra library URIs this archetype's library imports.
  ///
  /// A field may name a type declared outside the emitted library; the
  /// emitter resolves the ones it can find under `lib/` itself, and this list
  /// carries the rest (a package type, a relative sibling path) so the
  /// emitted file compiles instead of naming an undefined class (#498).
  final List<String> imports;

  /// The entity's wire-envelope schema version, emitted as
  /// `schemaVersion: <n>` on `@ZorphyEntity` (#525).
  ///
  /// Entity-only: the other archetypes do not declare a wire version. `null`
  /// leaves zorphy's default of `1`.
  final int? schemaVersion;

  /// The upcaster function the descriptor's `migrateWire` resolves to,
  /// emitted as `migrateWireName: #<name>` on `@ZorphyEntity` (#525).
  ///
  /// The emitter also imports `lib/migrations/<entity>_migrate.dart`, where
  /// `zfa entity migrate` writes that function, so the symbol resolves from
  /// the entity library. Entity-only, like [schemaVersion].
  final String? migrateWireName;

  /// `@ZorphyMock` hints per field name (zuraffa_codegen#616).
  ///
  /// Zorphy's mock seeder only knows the types in its own generation surface;
  /// a required field of any other type makes the paired entity test's seed
  /// throw. The seeder's documented remedy is a `@ZorphyMock` annotation on
  /// the field, which this map emits on that field's getter.
  final Map<String, MockSeed> mockSeeds;

  /// Creates an entity spec.
  const EntitySpec({
    required this.name,
    this.principalKey,
    this.fields = const [],
    this.intents = const [],
    this.archetype = ZorphyArchetype.entity,
    this.path,
    this.discriminator,
    this.explicitSubTypes = const [],
    this.implementsType,
    this.replaySafe = false,
    this.intentName,
    this.imports = const [],
    this.schemaVersion,
    this.migrateWireName,
    this.mockSeeds = const {},
  });

  /// The file this archetype is emitted to: [path] when given, else the legacy
  /// `lib/src/domain/entities/<snake>/<snake>.dart` location.
  String get outputPath =>
      path ??
      'lib/src/domain/entities/${snakeCase(name)}/${snakeCase(name)}.dart';
}
