/// Typed capability names a plugin can declare and depend on.
library;

/// A capability a plugin provides, and the unit of ordering between plugins.
///
/// Plugins declare `provides` and `dependsOn` as capability names rather
/// than plugin ids, so a dependency survives a plugin being swapped for
/// another implementation of the same capability.
extension type const Capability(String name) {
  /// Capabilities more than one plugin may legitimately provide.
  ///
  /// `ui` is the only one today: a view tree, a TUI screen and a composite
  /// scaffolder all emit UI, and they compose instead of competing. Every
  /// other capability stays exclusive, so two plugins claiming `entity` (for
  /// example) is still a wiring error.
  static const Set<String> _shared = <String>{'ui'};

  /// Whether exactly one plugin may provide this capability.
  ///
  /// A shared capability ([ui]) allows several providers; a dependent is
  /// ordered after every one of them.
  bool get isExclusive => !_shared.contains(name);

  /// The `entity` capability: reading and describing Zorphy entities.
  static const Capability entity = Capability('entity');

  /// The `usecase` capability: emitting use-case command types.
  static const Capability usecase = Capability('usecase');

  /// The `agent_tools` capability: emitting `@ZorphyIntent` command classes,
  /// their ephemeral use cases and the neutral agent tool pack descriptor
  /// (zuraffa_codegen#532).
  static const Capability agentTools = Capability('agent_tools');

  /// The `browser_rpc` capability: emitting the transport-neutral browser RPC
  /// seam, its neutral catalog/dispatcher and its two transports
  /// (zuraffa_codegen#632).
  static const Capability browserRpc = Capability('browser_rpc');

  /// The `repository` capability: emitting repository contracts.
  static const Capability repository = Capability('repository');

  /// The `di` capability: emitting dependency-injection wiring.
  static const Capability di = Capability('di');

  /// The `state` capability: emitting state and controller types.
  static const Capability state = Capability('state');

  /// The `ui` capability: emitting view and component trees.
  static const Capability ui = Capability('ui');

  /// The `route` capability: emitting typed routes and the router table.
  ///
  /// Distinct from [ui]: a route is a navigation edge, not a widget, and a
  /// feature may ship views without exposing a route (or a route table with no
  /// feature views of its own).
  static const Capability route = Capability('route');

  /// The `theme` capability: emitting the design-system theme spec and its
  /// reactive theme service (ZCG-010).
  static const Capability theme = Capability('theme');

  /// The `assets` capability: emitting the design system's typed asset and font
  /// constants, validated against the app's `pubspec.yaml` (ZCG-010).
  static const Capability assets = Capability('assets');

  /// The `form` capability: emitting the reactive form-field state slice
  /// (`<Entity>FormSlice<T>` — value / error / touched / dirty / debounced
  /// async validation, ZCG-006 / ZCG-010).
  static const Capability form = Capability('form');

  /// The `i18n` capability: emitting the typed localization surface
  /// (`<App>Strings`), ICU plural/gender messages and the reactive
  /// `activeLocale` signal, plus the identical-keys verify gate (ZCG-010 /
  /// issue #67).
  static const Capability i18n = Capability('i18n');
}
