part of 'zuraffa_package_emitter.dart';

/// The emitted pubspec and package-URI derivation of [ZuraffaPackageEmitter].
extension ZuraffaPackagePubspecEmitter on ZuraffaPackageEmitter {
  /// The `zuraffa` pubspec: `zuraffa_core` plus the manifest's runtime-only
  /// adapters **that the emitted files actually import** (issue #128), and no
  /// tool-time package (the zero-tool-time-deps invariant). The dependency set
  /// is owned by [Manifest.runtimeDependencies]
  /// (`arrrrny/zuraffa_codegen#99`) — the emitter renders it, never a literal —
  /// and an axis selection narrows it to the adapters its own files reference,
  /// so `--axes persistence` does not carry the capability axis's `crypto` /
  /// `uuid` (issue #201). Because the set narrows with the selection, the
  /// selection is the facade's **accumulated** content — a chain step states
  /// every axis that already landed plus its own, never a subtraction (the
  /// mixed-tree contract on `SelfHostAxis`). `zorphy_annotation` is added
  /// because the curated barrel re-exports the `@ZorphyEntity` / `@ZorphyState`
  /// / `@ZorphyIntent` archetype annotations, which live there, not in core
  /// (ZFA-002 / issue #116). The `test` dev-dependency lets the emitted package
  /// run its own `dart test` (`zfa self-host verify` acceptance, issue #128),
  /// `lints` unblocks the facade's intended
  /// `package:lints/recommended.yaml` include (#770), and `zuraffa_ci` carries
  /// the CI tool the facade's self-host emit/verify needs so a consumer that
  /// declares it re-emits without drift (#1880).
  String _pubspec(Manifest manifest, Iterable<String> emittedSources) {
    final imported = _importedPackages(emittedSources);
    final deps = <String, String>{
      for (final entry in manifest.runtimeDependencies.entries)
        if (imported.contains(entry.key)) entry.key: entry.value,
      if (imported.contains('zorphy_annotation'))
        'zorphy_annotation': _zorphyAnnotationConstraint(manifest),
      // A compatible range, never a bare exact pin (#553): the facade is
      // EMITTED from one core version, but ecosystem libraries depend on
      // `zuraffa_core: ^8.0.0-dev.N`, and an exact `8.0.0-dev.N` pin makes
      // those two constraints unsatisfiable in one solve. The lower bound is
      // the version the facade was emitted from (templated from the manifest,
      // never a literal) and the upper bound is the next major, so a solve
      // can pair the facade with a newer compatible kernel. The ceiling is
      // derived from the parsed major, never a literal `<8.0.0`: on the first
      // stable kernel (`8.0.0`) a literal ceiling would emit the empty range
      // `>=8.0.0 <8.0.0`. Recorded in the full-emission golden.
      // Quoted: an unquoted `>=…` is a YAML folded scalar, not a string.
      if (imported.contains('zuraffa_core'))
        'zuraffa_core':
            "'>=${manifest.coreVersion} "
            "<${Version.parse(manifest.coreVersion).major + 1}.0.0'",
    };
    final lines = <String>[
      'name: zuraffa',
      'description: Layer 3 runtime facade generated from zuraffa_core by '
          'zuraffa_codegen.',
      'version: ${manifest.coreVersion}',
      'repository: ${ZuraffaPackageEmitter._repositoryUrl}',
      'environment:',
      '  sdk: $emittedSdkConstraint',
      'dependencies:',
    ];
    for (final name in deps.keys.toList()..sort()) {
      lines.add('  $name: ${deps[name]}');
    }
    lines.addAll(<String>[
      'dev_dependencies:',
      // The facade declares the CI engine the reusable-dart caller runs, so a
      // consumer re-emitting the facade resolves `dart run zuraffa_ci:zci`
      // from its own package config (issue #1879, mirroring zuraffa_core).
      '  # The local + hosted CI engine: `scripts/local_ci.sh` drives the engine and',
      '  # the reusable-dart caller in ci.yaml resolves `dart run zuraffa_ci:zci`',
      '  # from this package config.',
      '  zuraffa_ci: ^1.5.7',
      // Declaring `lints` unblocks the facade's intended
      // `package:lints/recommended.yaml` include: its hand-written
      // `analysis_options.yaml` stays self-contained while the emitter owns
      // the pubspec and declares no `lints` (issue #770).
      '  lints: ^6.1.0',
      '  test: ^1.25.0',
      '  zuraffa_ci: $_facadeZuraffaCiConstraint',
    ]);
    return '${lines.join('\n')}\n';
  }

  /// The `package:` URIs the emitted [sources] import or re-export, by package
  /// name.
  ///
  /// The scan is over this emitter's **own** output, whose
  /// `package:`-imported directives `code_builder` renders one per line; it is
  /// never a scan of an input library, whose types are resolved through the
  /// analyzer (AGENTS.md rule 1). The `import` / `export` forms both count: the
  /// barrel contributes `zorphy_annotation` through a re-export, and the
  /// capability providers contribute `crypto` / `uuid` through imports.
  Set<String> _importedPackages(Iterable<String> sources) {
    final packages = <String>{};
    for (final source in sources) {
      for (final line in source.split('\n')) {
        final uri = _packageUri(line);
        if (uri == null) continue;
        packages.add(uri.split('/').first);
      }
    }
    return packages;
  }

  /// The `package:` URI one emitted [line] imports or re-exports, or `null`.
  ///
  /// Deliberately not a regular expression: every equivalent character-class
  /// rewrite of one (`[^/']` → `[^*']`) lands the same package name, so the
  /// mutation gate can never kill it (AGENTS.md rule 14 — change the shape, not
  /// the scope).
  String? _packageUri(String line) {
    for (final directive in const <String>['import ', 'export ']) {
      if (!line.startsWith(directive)) continue;
      final rest = line.substring(directive.length);
      if (!rest.startsWith(_kPackageScheme)) continue;
      final close = rest.indexOf("'", 1);
      if (close < 0) return null;
      return rest.substring(_kPackageScheme.length, close);
    }
    return null;
  }

  /// The `zorphy_annotation` constraint the emitted facade pubspec pins
  /// (ZFA-002 / issue #116): the curated barrel re-exports the archetype
  /// annotations, which live in `zorphy_annotation`, so the facade depends on
  /// it.
  ///
  /// The manifest carries the pin `zuraffa_core` itself declares, so the facade
  /// can never sit below its kernel. This package's own line is a floor on top
  /// of it: a facade that re-exports the archetype annotations the generator
  /// emitted must not resolve an annotation below the one that emitted them,
  /// and the kernel's pin can trail this generator's line for a release window
  /// (arrrrny/zuraffa_core#342). The intersection decides: when it is exactly
  /// this package's line, that line is emitted with its caret text; when it is
  /// exactly the kernel's pin, that pin is kept; a partial overlap emits the
  /// intersection itself, so the facade is never below the floor and never
  /// contradicts its kernel. An unsatisfiable pin is kept: no emitted constraint
  /// can satisfy both, and the facade must not contradict its own kernel
  /// (issue #770). Non-caret ranges are quoted so YAML preserves their text.
  String _zorphyAnnotationConstraint(Manifest manifest) {
    final declared = VersionConstraint.parse(
      manifest.zorphyAnnotationConstraint,
    );
    final floor = VersionConstraint.parse(packageZorphyAnnotationConstraint);
    final intersection = declared.intersect(floor);
    if (intersection == floor) return packageZorphyAnnotationConstraint;
    final selected = intersection == declared || intersection.isEmpty
        ? manifest.zorphyAnnotationConstraint
        : intersection.toString();
    return selected.startsWith('^') ? selected : "'$selected'";
  }

  /// The `package:` scheme an emitted directive URI starts with.
}

const String _kPackageScheme = "'package:";

/// The `zuraffa_ci` line the emitted facade pubspec declares in
/// `dev_dependencies` (issue #1880).
///
/// A caret range, never an exact pin, so a consumer carrying a newer
/// zuraffa_ci still resolves; it must stay equal to the constraint the
/// zuuraffa consumer commits (currently `^1.5.7`) or the next self-host
/// emit byte-diffs as drift. Kept distinct from the `zuraffaCiConstraint`
/// scaffold floor (`^1.5.1`, declared in `lib/src/ci/ci_scaffold.dart`):
/// the facade needs the newer line the zuuraffa consumer already carries.
const String _facadeZuraffaCiConstraint = '^1.5.7';
