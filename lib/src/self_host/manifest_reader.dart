/// The Layer 3 self-host manifest and its reader (ZCG-011 / issue #45).
///
/// The self-host emitter turns `zuraffa_core`'s public-surface allowlist into a
/// deterministic [Manifest]: the set of symbols Layer 3 re-exports, plus
/// the capability adapters and Flutter-bridge widgets the three-layer split
/// (`arrrrny/zuraffa#2259`) requires. The reader resolves the allowlist through
/// the analyzer AST (AGENTS.md rule 1) — never a regex over source — so prose in
/// a comment can never be mistaken for an export.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// One capability Layer 3 adapts (e.g. `session`, `i18n`).
///
/// A capability selects the capability-axis providers that implement it
/// (`clock` → `SystemClockProvider` + `VirtualClockProvider`, `session` →
/// `InMemorySessionProvider` + `PersistedSessionProvider`); the pairing lives
/// in `CapabilityFactory.capabilityProviders`, and the `zuraffa` emitter
/// declares exactly these providers. The descriptor is the Layer 2 record of
/// that obligation; it carries no kernel type (AGENTS.md rule 1).
class CapabilityDescriptor {
  /// Creates a capability descriptor for [name] (snake_case).
  const CapabilityDescriptor({required this.name});

  /// The clean capability name, e.g. `'session'`, `'i18n'`.
  final String name;

  /// The legacy typed-adapter name for this capability, e.g.
  /// `ZfaSessionAdapter`.
  ///
  /// Retained for the collision bookkeeping ([Manifest.adapterSymbols]) and
  /// equality only: the capability axis emits real provider classes from
  /// `CapabilityFactory`, not adapters.
  String get adapterClass => 'Zfa${_pascal(name)}Adapter';

  /// The snake_case module stem, e.g. `'session'`, `'i18n'`.
  String get moduleStem => name;

  @override
  bool operator ==(Object other) =>
      other is CapabilityDescriptor && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'CapabilityDescriptor($name)';
}

/// One Flutter-bridge widget Layer 3 exposes (e.g. `CleanView`).
///
/// A bridge becomes a widget class in `package:zuraffa_flutter`. Bridges are
/// disjoint from the core surface and the capability adapters, which is the
/// zero-symbol-collision invariant (BUG-1173 / spec 014).
class WidgetBridgeDescriptor {
  /// Creates a bridge descriptor for the [widgetClass] (PascalCase).
  const WidgetBridgeDescriptor({required this.widgetClass});

  /// The bridge widget class name, e.g. `'CleanView'`.
  final String widgetClass;

  /// The snake_case module stem, e.g. `'clean_view'`.
  String get moduleStem => _snake(widgetClass);

  @override
  bool operator ==(Object other) =>
      other is WidgetBridgeDescriptor && other.widgetClass == widgetClass;

  @override
  int get hashCode => widgetClass.hashCode;

  @override
  String toString() => 'WidgetBridgeDescriptor($widgetClass)';
}

/// The resolved Layer 3 self-host manifest.
///
/// [coreVersion] and [runtimeDependencies] are the declarations the `zuraffa`
/// emitter renders its version line and dependency set from;
/// [capabilities] now drives which capability providers (and which of those
/// dependencies) the facade emits. [publicSurface] and [bridges] record the
/// manifest's declared obligations for collision bookkeeping and equality
/// only — they do not drive `zuraffa` emission, whose barrel comes from the
/// curated `ZfaLayerSpec` allowlist (issue #128) and whose bridge widgets
/// belong to the Flutter emitter. The manifest is a value object: two
/// manifests with equal fields are equal, which is what the determinism gate
/// pins; equality deliberately follows the declared obligations, not the
/// emitted bytes.
class Manifest {
  /// Creates a manifest.
  const Manifest({
    required this.coreVersion,
    required this.publicSurface,
    required this.capabilities,
    required this.bridges,
    this.runtimeDependencies = ManifestReader.kRuntimeDependencies,
    this.zorphyAnnotationConstraint =
        ManifestReader.defaultZorphyAnnotationConstraint,
  });

  /// The `zuraffa_core` version the surface was read from, e.g.
  /// `'8.0.0-dev.1'`.
  final String coreVersion;

  /// The sorted, de-duplicated core public-surface symbols the manifest was
  /// read from.
  ///
  /// Bookkeeping only — the collision set and equality. It does **not** drive
  /// `zuraffa` emission: since issue #128 the facade barrel re-exports the
  /// curated `ZfaLayerSpec` allowlist, so a manifest differing only in this
  /// list emits a byte-identical `zuraffa` package while comparing unequal.
  final List<String> publicSurface;

  /// The capability adapters Layer 3 declares.
  ///
  /// Drives the `zuraffa` capability emission: each name is resolved through
  /// `CapabilityFactory.capabilityProviders` to the provider modules the
  /// facade emits (an unknown name fails closed). The list is also part of
  /// `==` / `hashCode`, so a manifest differing only here compares unequal
  /// while emitting a different facade too.
  final List<CapabilityDescriptor> capabilities;

  /// The Flutter-bridge widgets Layer 3 declares.
  ///
  /// Consumed by the Flutter-bridge emitter (one bridge file per widget) and by
  /// the collision/equality bookkeeping; it does not affect `zuraffa` emission
  /// (issue #128).
  final List<WidgetBridgeDescriptor> bridges;

  /// The `zorphy_annotation` constraint the emitted `zuraffa` pubspec declares.
  ///
  /// Derived from the `zuraffa_core` package the surface was read from, so the
  /// facade can never declare an annotation floor its own kernel does not
  /// accept. A hand-built manifest falls back to
  /// [ManifestReader.defaultZorphyAnnotationConstraint].
  final String zorphyAnnotationConstraint;

  /// The versioned runtime-only adapters the `zuraffa` facade depends on
  /// (never `zuraffa_core`, which the emitter pins to [coreVersion], and never
  /// a tool-time package). This is the single owner of the Layer 3 runtime
  /// boundary (`arrrrny/zuraffa#2324` / `#2325`): the emitter renders its
  /// dependency set from this map, so the boundary is data, not a literal in
  /// the emitter (`arrrrny/zuraffa_codegen#99`). Sorted by name when rendered.
  ///
  /// It is the **ceiling**, not the rendered set: the emitter declares the
  /// entries its emitted files actually import, so a narrowed manifest never
  /// declares a dependency no emitted file imports, and an `--axes` selection
  /// narrows it to the adapters that selection references — `--axes persistence`
  /// carries no `crypto` / `uuid`, which belong to the capability axis
  /// (arrrrny/zuraffa_codegen#201, and the accumulated-selection contract on
  /// `SelfHostAxis`).
  final Map<String, String> runtimeDependencies;

  /// The legacy adapter class names, kept for collision bookkeeping only.
  ///
  /// The capability axis emits provider classes, not adapters; the names still
  /// participate in [collisions] and equality so the manifest's declared
  /// obligation set stays comparable.
  List<String> get adapterSymbols =>
      capabilities.map((c) => c.adapterClass).toList(growable: false);

  /// The bridge widget names the `zuraffa_flutter` package declares.
  List<String> get bridgeSymbols =>
      bridges.map((b) => b.widgetClass).toList(growable: false);

  /// Symbols that appear in more than one emitted namespace — the collision
  /// the two-barrel invariant forbids. Empty on a well-formed manifest.
  List<String> get collisions {
    final seen = <String>{};
    final collisions = <String>{};
    for (final group in [publicSurface, adapterSymbols, bridgeSymbols]) {
      for (final symbol in group) {
        if (!seen.add(symbol)) collisions.add(symbol);
      }
    }
    return collisions.toList()..sort();
  }

  @override
  bool operator ==(Object other) =>
      other is Manifest &&
      other.coreVersion == coreVersion &&
      _listEquals(other.publicSurface, publicSurface) &&
      _listEquals(other.capabilities, capabilities) &&
      _listEquals(other.bridges, bridges) &&
      _mapEquals(other.runtimeDependencies, runtimeDependencies) &&
      other.zorphyAnnotationConstraint == zorphyAnnotationConstraint;

  @override
  int get hashCode => Object.hash(
    coreVersion,
    Object.hashAll(publicSurface),
    Object.hashAll(capabilities),
    Object.hashAll(bridges),
    Object.hashAll(
      runtimeDependencies.entries.map((e) => '${e.key}:${e.value}').toList()
        ..sort(),
    ),
    zorphyAnnotationConstraint,
  );

  @override
  String toString() =>
      'Manifest('
      'coreVersion: $coreVersion, '
      '${publicSurface.length} symbols, '
      '${capabilities.length} capabilities, '
      '${bridges.length} bridges, '
      '${runtimeDependencies.length} runtime deps, '
      'zorphy_annotation: $zorphyAnnotationConstraint)';
}

/// Reads a [Manifest] from a `zuraffa_core` allowlist barrel.
///
/// The barrel is parsed with the analyzer; every `export` directive is followed
/// (relative to the barrel) with a visited set so a re-export cycle terminates.
/// A `show` clause keeps only its names, a `hide` clause drops its names, and a
/// bare export contributes the target library's declarations. A library also
/// contributes its own top-level declarations, so a leaf source file is read
/// directly.
///
/// Only `export` directives are followed: `part` / `part of` are not traversed.
/// A leaf source read directly that splits its surface across `part` files will
/// under-report [Manifest.publicSurface]. This is sound for an export-only
/// allowlist like `zuraffa_core`'s; a barrel that relies on `part` files to
/// expose its surface is out of scope.
final class ManifestReader {
  /// Creates a reader over the allowlist barrel at [coreBarrelPath].
  ///
  /// The pins are **derived from the `zuraffa_core` package that owns
  /// [coreBarrelPath]** — its `pubspec.yaml` supplies the version the facade
  /// must pin and the `zorphy_annotation` constraint the facade must declare.
  /// A literal default drifted (the emitted facade pinned `8.0.0-dev.6` while
  /// the kernel was on `8.0.0-dev.12`, and `^3.0.2` while the kernel required
  /// `^3.3.1`), so the value is read, never assumed.
  ///
  /// When the barrel's package has no readable `pubspec.yaml` — a fixture
  /// barrel, or a caller that supplies its own pins — the defaults apply.
  factory ManifestReader({
    required String coreBarrelPath,
    String? coreVersion,
    String? zorphyAnnotationConstraint,
  }) {
    final pin = _readCorePin(coreBarrelPath);
    return ManifestReader._(
      coreBarrelPath: coreBarrelPath,
      coreVersion: coreVersion ?? pin.coreVersion,
      zorphyAnnotationConstraint:
          zorphyAnnotationConstraint ?? pin.zorphyAnnotationConstraint,
    );
  }

  const ManifestReader._({
    required this.coreBarrelPath,
    required this.coreVersion,
    required this.zorphyAnnotationConstraint,
  });

  /// The default `zuraffa_core` prerelease line this generator targets.
  ///
  /// The facade this generator emits consumes the durable runtime kernel —
  /// `ZfaTaskRunner`, `ZfaSupervisor`, the single-owner storage seams — through
  /// `package:zuraffa_core/durable.dart`, which first ships on this line. An
  /// older pin resolves to a core without that barrel, and the emitted package
  /// fails to compile against the very kernel it was read from.
  static const String defaultCoreVersion = '8.0.0-dev.6';

  /// The `zorphy_annotation` floor used when the core package cannot be read.
  static const String defaultZorphyAnnotationConstraint = '^3.0.2';

  /// The capabilities Layer 3 adapts, and the only ones it may declare.
  ///
  /// Must equal `CapabilityFactory.capabilityNames`: a name here without an
  /// emitter is a manifest that silently emits nothing, and a name the factory
  /// can emit but this list omits is a capability nobody can ask for. The pair
  /// is pinned by `test/self_host/capability_factory_test.dart`.
  ///
  /// The v7 line also shipped `secure_storage`, `biometrics`, `share`,
  /// `clipboard`, `app_update`, `device` and `mcp`; none has an emitter, and
  /// none is in the v8 facade.
  static const List<String> kCapabilities = <String>[
    'clock',
    'crypto_hash',
    'i18n',
    'idempotency_owner',
    'key_value_store',
    'random_id',
    'scheduler',
    'session',
  ];

  /// The five Flutter-bridge widgets Layer 3 exposes.
  static const List<String> kBridges = <String>[
    'CleanView',
    'ControlledWidget',
    'ZfaSignalBuilder',
    'ZuraffaAppRunner',
    'FlutterUncaughtErrorBridge',
    'ZfaScope',
  ];

  /// The single owner of the Layer 3 runtime dependency boundary
  /// (`arrrrny/zuraffa#2324` / `#2325`): the versioned runtime-only adapters
  /// the `zuraffa` facade depends on. `zuraffa_core` is pinned separately by
  /// the emitter (to the manifest's [Manifest.coreVersion]) and tool-time
  /// / Flutter packages are excluded by construction — `go_router` is a
  /// Flutter-consumer concern and is deliberately absent
  /// (`arrrrny/zuraffa_codegen#99`).
  ///
  /// This is the full-capability set (issue #128): `crypto` for the SHA-256
  /// capability provider and `uuid` for the UUID random-id provider. The
  /// emitter declares only the entries the manifest's capabilities resolve
  /// to, so a facade narrowed to `session` declares neither. `sqlite3` is the
  /// native driver the emitted `SqliteDurableStorage` backend imports (issue
  /// #419): the DI axis always emits that backend, so the dependency is
  /// declared whenever the emitted sources import it. `get_it` / `hive_ce`
  /// are NOT declared — `ZfaContainer` is a plain Dart locator
  /// and no emitted file imports those drivers. A declared-but-unimported
  /// dependency fails the dependency gate
  /// (`test/self_host/zuraffa_dependency_gate_test.dart`).
  static const Map<String, String> kRuntimeDependencies = <String, String>{
    'crypto': '^3.0.0',
    'http': '^1.2.0',
    // sqlite3 3.x loads SQLite through Dart build hooks and deprecates
    // `dispose()` in favor of `close()` (arrrrny/zuraffa_codegen#594): the
    // emitted adapter calls `close()`, so the floor is the 3.x major.
    'sqlite3': '^3.0.0',
    'uuid': '^4.0.0',
  };

  /// The allowlist barrel to read.
  final String coreBarrelPath;

  /// The `zuraffa_core` version recorded on the manifest.
  final String coreVersion;

  /// The `zorphy_annotation` constraint recorded on the manifest.
  final String zorphyAnnotationConstraint;

  /// Reads the manifest. Deterministic: the same barrel yields an equal result.
  Manifest read() {
    final symbols = <String>{};
    _follow(File(coreBarrelPath), symbols, <String>{});
    return Manifest(
      coreVersion: coreVersion,
      publicSurface: symbols.toList()..sort(),
      capabilities: kCapabilities
          .map((name) => CapabilityDescriptor(name: name))
          .toList(growable: false),
      bridges: kBridges
          .map((name) => WidgetBridgeDescriptor(widgetClass: name))
          .toList(growable: false),
      runtimeDependencies: kRuntimeDependencies,
      zorphyAnnotationConstraint: zorphyAnnotationConstraint,
    );
  }

  /// Reads the pins out of the `zuraffa_core` package that owns [coreBarrelPath].
  ///
  /// [coreBarrelPath] is `<coreRoot>/lib/<barrel>.dart`, so the package root is
  /// two directories up. Anything unreadable falls back to the documented
  /// defaults rather than guessing.
  static ({String coreVersion, String zorphyAnnotationConstraint}) _readCorePin(
    String coreBarrelPath,
  ) {
    const fallback = (
      coreVersion: defaultCoreVersion,
      zorphyAnnotationConstraint: defaultZorphyAnnotationConstraint,
    );
    final root = p.dirname(p.dirname(p.absolute(coreBarrelPath)));
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return fallback;
    final doc = loadYaml(pubspec.readAsStringSync());
    if (doc is! YamlMap) return fallback;
    final version = doc['version'];
    final dependencies = doc['dependencies'];
    final zorphy = dependencies is YamlMap
        ? dependencies['zorphy_annotation']
        : null;
    return (
      coreVersion: version is String && version.trim().isNotEmpty
          ? version.trim()
          : fallback.coreVersion,
      zorphyAnnotationConstraint: zorphy is String && zorphy.trim().isNotEmpty
          ? zorphy.trim()
          : fallback.zorphyAnnotationConstraint,
    );
  }

  /// Collects [file]'s own declarations and the symbols its exports expose into
  /// [out], guarding against re-export cycles through [visited].
  void _follow(File file, Set<String> out, Set<String> visited) {
    final canonical = p.normalize(file.absolute.path);
    if (!visited.add(canonical) || !file.existsSync()) return;
    final unit = parseString(content: file.readAsStringSync()).unit;
    out.addAll(_declaredNames(unit));
    for (final directive in unit.directives) {
      if (directive is! ExportDirective) continue;
      final uri = directive.uri.stringValue;
      if (uri == null) continue;
      final target = File(p.join(p.dirname(canonical), uri));
      final show = _names(directive.combinators, isShow: true);
      final hide = _names(directive.combinators, isShow: false) ?? const [];
      if (show != null) {
        out.addAll(show.where((name) => !hide.contains(name)));
        continue;
      }
      final collected = <String>{};
      _follow(target, collected, visited);
      collected.removeAll(hide.toSet());
      out.addAll(collected);
    }
  }

  /// The `show`/`hide` name lists of [combinators], or `null` when the
  /// requested kind is absent.
  List<String>? _names(
    NodeList<Combinator> combinators, {
    required bool isShow,
  }) {
    for (final combinator in combinators) {
      if (isShow && combinator is ShowCombinator) {
        return combinator.shownNames.map((n) => n.name).toList();
      }
      if (!isShow && combinator is HideCombinator) {
        return combinator.hiddenNames.map((n) => n.name).toList();
      }
    }
    return null;
  }

  /// The top-level declared names of [unit] (classes, enums, mixins,
  /// extensions, typedefs, functions).
  List<String> _declaredNames(CompilationUnit unit) {
    final names = <String>[];
    for (final declaration in unit.declarations) {
      final name = switch (declaration) {
        ClassDeclaration(:final namePart) => namePart.typeName.lexeme,
        EnumDeclaration(:final namePart) => namePart.typeName.lexeme,
        MixinDeclaration(:final name) => name.lexeme,
        ExtensionDeclaration(:final name) => name?.lexeme,
        FunctionDeclaration(:final name) => name.lexeme,
        TypeAlias(:final name) => name.lexeme,
        _ => null,
      };
      if (name != null) names.add(name);
    }
    return names;
  }
}

/// Whether two lists are element-wise equal.
bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Whether two maps have the same keys and values.
bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}

/// `PascalCase` -> `pascal_case` (already-snake input passes through).
String _snake(String pascal) {
  final chars = <String>[];
  for (var i = 0; i < pascal.length; i++) {
    final char = pascal[i];
    final code = char.codeUnitAt(0);
    if (i > 0 && code >= 0x41 && code <= 0x5A) chars.add('_');
    chars.add(char.toLowerCase());
  }
  return chars.join();
}

/// `snake_case` -> `SnakeCase`.
String _pascal(String snake) {
  final parts = snake.split('_').where((part) => part.isNotEmpty).toList();
  final chars = <String>[];
  for (final part in parts) {
    chars.add(part[0].toUpperCase());
    chars.add(part.substring(1));
  }
  return chars.join();
}
