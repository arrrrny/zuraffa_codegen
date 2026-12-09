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

/// One capability Layer 3 adapts (e.g. `session`, `secure_storage`).
///
/// A capability is a **name the capability axis resolves**: it keys
/// `CapabilityFactory.capabilityProviders`, whose providers become one
/// `lib/src/capabilities/*_provider.dart` module each in `package:zuraffa`
/// (`clock` → the system and virtual clock providers, `session` → the in-memory
/// and persisted session providers). The list a manifest declares is therefore
/// the axis that decides which provider files — and which runtime dependencies
/// — the facade is emitted with (`arrrrny/zuraffa_codegen#241` / #242). The
/// descriptor is the Layer 2 record of that obligation; it carries no kernel
/// type (AGENTS.md rule 1).
class CapabilityDescriptor {
  /// Creates a capability descriptor for [name] (snake_case).
  const CapabilityDescriptor({required this.name});

  /// The clean capability name, e.g. `'session'`, `'crypto_hash'`.
  final String name;

  /// The adapter class name this capability was booked under in the v6/v7
  /// façade, e.g. `ZfaSessionAdapter`.
  ///
  /// v8 emits real providers, not adapters: [name] is resolved through
  /// `CapabilityFactory.capabilityProviders` and no `Zfa*Adapter` type exists.
  /// The name survives only as bookkeeping for [Manifest.adapterSymbols] and
  /// the collision set, so a manifest that collides with a v7 adapter symbol is
  /// still detected.
  String get adapterClass => 'Zfa${_pascal(name)}Adapter';

  /// The snake_case module stem, e.g. `'session'`, `'secure_storage'`.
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
/// emitter renders its version line and dependency set from; [capabilities] is
/// the axis that decides **which** capability providers exist, and therefore
/// which of [runtimeDependencies] the emitted facade actually declares
/// (`arrrrny/zuraffa_codegen#241` / #242, resolved through
/// `CapabilityFactory.capabilityProviders`). [publicSurface] and [bridges] stay
/// bookkeeping for the collision set and equality — the barrel re-exports the
/// curated `ZfaLayerSpec` allowlist and [bridges] feeds the Flutter emitter
/// (issue #128). The manifest is a value
/// object: two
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

  /// The capabilities Layer 3 emits providers for.
  ///
  /// The axis the `zuraffa` package is emitted against: each name resolves to
  /// its providers through `CapabilityFactory.capabilityProviders`, so this list
  /// decides which `lib/src/capabilities/*` files exist, which external
  /// packages the emitted pubspec declares, and which provider the emitted
  /// smoke test probes (`arrrrny/zuraffa_codegen#241` / #242). A name without an
  /// emitter fails closed (`ArgumentError`) instead of silently emitting
  /// nothing. The field still participates in `==` / `hashCode`, so the
  /// manifest pins its full declared obligation set.
  final List<CapabilityDescriptor> capabilities;

  /// The Flutter-bridge widgets Layer 3 declares.
  ///
  /// Consumed by the Flutter-bridge emitter (one bridge file per widget) and by
  /// the collision/equality bookkeeping; unlike [Manifest.capabilities] it does
  /// not affect `zuraffa` emission (issue #128).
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
  /// boundary (`arrrrny/zuraffa#2324` / `#2325`): the emitter renders the
  /// subset the resolved capabilities import, so the boundary is data, not a
  /// literal in the emitter (`arrrrny/zuraffa_codegen#99`). Sorted by name when
  /// rendered.
  ///
  /// It is the **ceiling**, not the rendered set: the emitter declares the
  /// entries its emitted files actually import, so an `--axes` selection
  /// narrows it to the adapters that selection references — `--axes persistence`
  /// carries no `crypto` / `uuid`, which belong to the capability axis
  /// (arrrrny/zuraffa_codegen#201, and the accumulated-selection contract on
  /// `SelfHostAxis`).
  final Map<String, String> runtimeDependencies;

  /// The adapter class names the `zuraffa` package declares.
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
    'random_id',
    'session',
  ];

  /// The five Flutter-bridge widgets Layer 3 exposes.
  static const List<String> kBridges = <String>[
    'CleanView',
    'ControlledWidget',
    'ZfaSignalBuilder',
    'ZuraffaAppRunner',
    'FlutterUncaughtErrorBridge',
  ];

  /// The single owner of the Layer 3 runtime dependency boundary
  /// (`arrrrny/zuraffa#2324` / `#2325`): the versioned runtime-only adapters
  /// the `zuraffa` facade depends on. `zuraffa_core` is pinned separately by
  /// the emitter (to the manifest's [Manifest.coreVersion]) and tool-time
  /// / Flutter packages are excluded by construction — `go_router` is a
  /// Flutter-consumer concern and is deliberately absent
  /// (`arrrrny/zuraffa_codegen#99`).
  ///
  /// The set is exactly what the emitted files import (issue #128): `crypto`
  /// by the SHA-256 capability provider and `uuid` by the UUID random-id
  /// provider. `get_it` / `hive_ce` / `sqlite3` are NOT declared — the
  /// persistence adapters route every payload through `ZfaStore<T>` and the
  /// `get_it`-shaped container is a plain Dart locator, so no emitted file
  /// imports those drivers. A declared-but-unimported dependency fails the
  /// dependency gate (`test/self_host/zuraffa_dependency_gate_test.dart`).
  ///
  /// This map is the **full** boundary; the emitter declares only the entries
  /// the resolved capabilities actually import
  /// (`CapabilityFactory.dependenciesOf`), so a manifest without `crypto_hash`
  /// or `random_id` declares neither `crypto` nor `uuid` (issue #242).
  static const Map<String, String> kRuntimeDependencies = <String, String>{
    'crypto': '^3.0.0',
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
