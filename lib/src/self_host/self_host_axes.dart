/// The Layer 3 axis vocabulary `zfa self-host emit|verify --axes` selects
/// (issue #201).
///
/// `zfa self-host emit` composed every axis factory unconditionally, so a
/// consumer whose per-axis chain moves the codegen pin **one axis at a time**
/// could not land a single step: the first step that moved the pin took the
/// whole facade with it (`arrrrny/zuraffa#2367`, the option-1 decision record).
/// The selection is **stated** — `--axes capability,persistence` — and never
/// inferred from a target tree, so a subset checkout can never be silently
/// verified against the all-axes default. An absent selection means [all],
/// which keeps the default emission byte-identical.
///
/// ## The mixed-tree contract: a selection is the facade's ACCUMULATED content
///
/// The shared trio — the `lib/zuraffa.dart` barrel, the `pubspec.yaml` and the
/// smoke test — is derived from the **selection alone** (stated, never read off
/// the target). So the selection does not mean "re-emit these files and leave
/// everything else as it was": it IS the facade's content. A per-axis chain
/// step therefore states **every axis that has already landed plus its own**
/// — ZFA-003 `persistence`, then ZFA-004 `persistence,capability`, then
/// `persistence,capability,link`, … — and the emitted tree is `dart pub get` /
/// `dart analyze` clean at every step, because the on-disk files and the derived
/// pubspec describe the same axes.
///
/// A step that DROPS an axis whose files the target still carries (a full
/// emission followed by `--axes persistence`) is outside the contract: the
/// derived pubspec declares only the persistence imports while the tolerated
/// capability providers still import `crypto` / `uuid`, so the tree no longer
/// resolves. `SelfHostVerifier` tolerates a file of an unselected axis — it is
/// neither expected nor drift — which is what makes an **in-flight** step
/// gradeable, not a licence to subtract an axis from a landed facade
/// (arrrrny/zuraffa_codegen#244).
library;

/// One Layer 3 axis of the `zuraffa` facade: the factory family that emits it.
enum SelfHostAxis {
  /// The capability providers (`lib/src/capabilities/**`).
  capability('capability'),

  /// The `ZfaStoreAdapter<T>` data sources (`lib/src/persistence/**`).
  persistence('persistence'),

  /// The `ZfaLink` transports (`lib/src/link/**`).
  link('link'),

  /// The container, its `get_it`-shaped adapter, the bootstrap and the durable
  /// storage seams (`lib/src/di/**`, `lib/src/infrastructure/durable/**`).
  di('di'),

  /// The proof harness and world differential gate (`lib/src/testing/**` plus
  /// the `lib/zuraffa_testing.dart` barrel).
  testing('testing'),

  /// The `ZfaRoute` runtime a generated `<View>Route` binds against
  /// (`lib/src/route/**`, issue #239).
  route('route');

  const SelfHostAxis(this.wireName);

  /// The name the CLI accepts for this axis, e.g. `capability`.
  final String wireName;

  /// Every axis, in the order the emitter composes its factories.
  static const List<SelfHostAxis> ordered = <SelfHostAxis>[
    SelfHostAxis.capability,
    SelfHostAxis.persistence,
    SelfHostAxis.link,
    SelfHostAxis.di,
    SelfHostAxis.testing,
    SelfHostAxis.route,
  ];

  /// Every axis — what an absent `--axes` means.
  static const Set<SelfHostAxis> all = <SelfHostAxis>{
    SelfHostAxis.capability,
    SelfHostAxis.persistence,
    SelfHostAxis.link,
    SelfHostAxis.di,
    SelfHostAxis.testing,
    SelfHostAxis.route,
  };

  /// Resolves a wire [name] to its axis, or `null` when [name] is no axis.
  static SelfHostAxis? fromWireName(String name) {
    for (final axis in ordered) {
      if (axis.wireName == name) return axis;
    }
    return null;
  }

  /// Parses a comma-separated [selection] such as `capability,testing`.
  ///
  /// The names are trimmed, so `capability, testing` is the same selection.
  /// An empty name or an axis this vocabulary does not have throws
  /// [SelfHostAxisFormatException]: a typo must never quietly narrow the
  /// emission to fewer axes than the caller asked for (issue #201).
  static Set<SelfHostAxis> parse(String selection) {
    final axes = <SelfHostAxis>{};
    for (final raw in selection.split(',')) {
      final name = raw.trim();
      if (name.isEmpty) {
        throw const SelfHostAxisFormatException('empty axis name');
      }
      final axis = fromWireName(name);
      if (axis == null) {
        throw SelfHostAxisFormatException('unknown axis $name');
      }
      axes.add(axis);
    }
    return axes;
  }
}

/// A `--axes` selection the vocabulary does not accept.
class SelfHostAxisFormatException implements Exception {
  /// Creates the refusal for [message], which names what was wrong.
  const SelfHostAxisFormatException(this.message);

  /// What was wrong, without the command's `self-host:` prefix.
  final String message;

  @override
  String toString() => message;
}
