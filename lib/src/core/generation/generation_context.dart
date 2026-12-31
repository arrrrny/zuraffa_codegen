/// The generation-session bag: config, filesystem, state store and progress.
///
/// Everything a generator needs to do its work without reaching for global
/// state lives here, so one session can run against an in-memory tree in a
/// test and the real one in the CLI with no code change.
library;

import 'package:yaml/yaml.dart';

import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/context/progress_reporter.dart';

/// Immutable inputs that shape one generation session.
class GenerationOptions {
  const GenerationOptions({
    this.outputDir = 'lib/src',
    this.dryRun = false,
    this.force = false,
    this.verbose = false,
  });

  /// Directory the generator writes under, relative to the session root.
  final String outputDir;

  /// Validate and report, but write nothing.
  final bool dryRun;

  /// Overwrite files whose content moved since planning.
  final bool force;

  /// Emit step-by-step progress.
  final bool verbose;
}

/// Session-store key carrying every output path this make run has already
/// planned.
///
/// A plugin plans before the transaction commits, so a file a sibling step in
/// the SAME run will write is not on disk yet. `runMake` publishes the
/// cumulative planned paths here before each plugin plans; an emitter that must
/// not reference an artifact it did not generate (the DI module's repository
/// binding, zuraffa_codegen#500) reads this together with the filesystem.
const String plannedOutputPathsKey = 'make.plannedOutputPaths';

/// Store key carrying a pending `path → content` replacement the make runner
/// applies to the staged batch before it commits.
///
/// A plugin may stage an operation for a shared artifact in an early step and
/// supersede it in a later step of the SAME run (the DI composition: step 1
/// creates it, step 2 merges into it and the batch commits once — a second
/// operation on the path would be a duplicate the transaction rejects). The
/// plugin records the final content here instead of adding a second operation;
/// `runMake` replaces the staged operation with it before the transaction
/// validates. Per-run: the store is fresh for every `runMake` call.
const String pendingPathReplacementsKey = 'make.pendingPathReplacements';

/// State and dependencies for a single generation session.
class GenerationContext {
  GenerationContext({
    required this.fileSystem,
    required this.store,
    this.options = const GenerationOptions(),
    ProgressReporter? progress,
  }) : progress = progress ?? NullProgressReporter();

  /// Builds a context rooted at [root] (the current directory by default).
  factory GenerationContext.create({
    GenerationOptions options = const GenerationOptions(),
    String? root,
    FileSystem? fileSystem,
    ContextStore? store,
    ProgressReporter? progress,
  }) {
    return GenerationContext(
      fileSystem: fileSystem ?? FileSystem.create(root: root),
      store: store ?? ContextStore(),
      options: options,
      progress:
          progress ??
          (options.verbose
              ? ConsoleProgressReporter(verbose: true)
              : NullProgressReporter()),
    );
  }

  /// All file I/O for this session goes here.
  final FileSystem fileSystem;

  /// Session-scoped state shared by plugins.
  final ContextStore store;

  /// What this session was asked to do.
  final GenerationOptions options;

  /// Where step updates go.
  final ProgressReporter progress;

  /// Directory the generator writes under.
  String get outputDir => options.outputDir;

  /// Whether the session is a dry run.
  bool get dryRun => options.dryRun;

  /// Whether generated files may overwrite tree drift.
  bool get force => options.force;

  /// Whether step-by-step progress is emitted.
  bool get verbose => options.verbose;

  /// The session root's parsed `pubspec.yaml`, or `null` when it is absent,
  /// unreadable, or not a YAML map.
  ///
  /// Read through [fileSystem] so an in-memory session sees the same document a
  /// real checkout does. A plugin reads it once and passes the map to
  /// [packageNameOf] and [isFlutterPackage], so every emitter decides from the
  /// same bytes.
  YamlMap? get pubspec {
    final files = fileSystem;
    if (!files.existsSync('pubspec.yaml')) return null;
    try {
      final decoded = loadYaml(files.readSync('pubspec.yaml'));
      return decoded is YamlMap ? decoded : null;
    } on Exception {
      // An unreadable file or malformed YAML reads as "no pubspec".
      return null;
    }
  }

  /// The `zuraffa_core` version this session's consumer resolves from its
  /// `pubspec.lock`, or `null` when the lock is absent, unreadable, or does not
  /// name the kernel.
  ///
  /// Read through [fileSystem] so an in-memory session sees the same document a
  /// real checkout does. Presentation emitters gate their imports on it: from
  /// the release that re-exports the zorphy annotation surface, importing
  /// `zuraffa_core` alone is sufficient and the direct `zorphy_annotation`
  /// import is redundant (arrrrny/zuraffa_codegen#1915).
  String? get lockedCoreVersion {
    final files = fileSystem;
    if (!files.existsSync('pubspec.lock')) return null;
    try {
      final document = loadYaml(files.readSync('pubspec.lock'));
      if (document is! YamlMap) return null;
      final packages = document['packages'];
      if (packages is! YamlMap) return null;
      final entry = packages['zuraffa_core'];
      if (entry is! YamlMap) return null;
      final version = entry['version'];
      return version is String && version.trim().isNotEmpty
          ? version.trim()
          : null;
    } on Exception {
      // An unreadable or malformed lock reads as "no locked version", which
      // emitters degrade on the same way an unparsable version does.
      return null;
    }
  }

  /// The `name:` [pubspec] declares, or `null`.
  static String? packageNameOf(YamlMap? pubspec) {
    final name = pubspec?['name'];
    return name is String ? name : null;
  }

  /// Whether [pubspec] describes a Flutter package (zuraffa_codegen#495, #518).
  ///
  /// A Flutter package declares the Flutter SDK (`sdk: flutter`) in a
  /// dependency section or carries a top-level `flutter:` section (a plugin
  /// manifest, assets, fonts). A `flutter_test` SDK dependency counts too: it
  /// imports `dart:ui`, so a package carrying it runs its tests under
  /// `flutter test`. Its generated tests must import
  /// `package:flutter_test/flutter_test.dart`: Flutter projects carry
  /// `flutter_test` and not the standalone `test` package, so the `test`
  /// import is a compile error there. An absent or unreadable pubspec is not a
  /// Flutter package.
  static bool isFlutterPackage(YamlMap? pubspec) {
    if (pubspec == null) return false;
    if (pubspec.containsKey('flutter')) return true;
    for (final section in const ['dependencies', 'dev_dependencies']) {
      final dependencies = pubspec[section];
      if (dependencies is! Map) continue;
      for (final package in const ['flutter', 'flutter_test']) {
        final dependency = dependencies[package];
        if (dependency is Map && dependency['sdk'] == 'flutter') return true;
      }
    }
    return false;
  }
}
