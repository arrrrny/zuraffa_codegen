import 'dart:async';
import 'dart:io';

import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// One compiles-clean fixture: a name and the files of its throwaway package.
///
/// A fixture is the unit the gate fans out over: it gets its own project
/// directory under the gate's workspace, its own `dart pub get` and its own
/// `dart analyze`, and its own slice of the per-fixture timeout budget.
final class CompilesCleanFixture {
  CompilesCleanFixture({required this.name, required Map<String, String> files})
    : files = Map<String, String>.unmodifiable(files);

  /// The fixture name — what a failure report quotes, and the sort key that
  /// makes the report deterministic.
  final String name;

  /// The fixture package's files, keyed by path relative to the project root
  /// (`pubspec.yaml`, `lib/fixture.dart`, …).
  final Map<String, String> files;
}

/// What one fixture's toolchain run produced.
///
/// A value rather than a thrown error: the gate aggregates **every** failure
/// into one report (`zuraffa_codegen#160`), so one broken fixture is a field,
/// not an abort.
final class CompilesCleanOutcome {
  const CompilesCleanOutcome({
    required this.name,
    required this.project,
    this.pubGet,
    this.analyze,
    this.timeout,
    this.error,
    required this.elapsed,
  });

  /// The fixture this outcome belongs to.
  final String name;

  /// The throwaway project the fixture was written to and analyzed in.
  final String project;

  /// `dart pub get`, when it ran.
  final ZfaProcessResult? pubGet;

  /// `dart analyze`, when it ran.
  final ZfaProcessResult? analyze;

  /// The budget that expired, when the fixture never finished. Its slot is
  /// released on timeout, so one hanging `dart analyze` cannot consume the
  /// gate's whole budget (`dart:io` cannot tree-kill, so an orphaned child is
  /// the seam's known limitation — documented, not hidden).
  final Duration? timeout;

  /// The failure text when the fixture never ran at all — a `ProcessException`
  /// from the seam, or any other unexpected throw.
  final String? error;

  /// Wall clock this fixture occupied its pool slot.
  final Duration elapsed;

  /// Whether every step of this fixture succeeded.
  bool get passed =>
      timeout == null &&
      error == null &&
      pubGet?.exitCode == 0 &&
      analyze?.exitCode == 0;

  /// The single line a report quotes: the first diagnostic of the step that
  /// failed, never the whole analyzer log.
  String get firstDiagnostic {
    final budget = timeout;
    if (budget != null) return 'timed out after ${_durationText(budget)}';

    final failure = error;
    if (failure != null) return _firstLine(failure, 'could not run');

    final get = pubGet;
    if (get != null && get.exitCode != 0) {
      return _firstLine(
        get.stderr.isNotEmpty ? get.stderr : get.stdout,
        'dart pub get exited ${get.exitCode}',
      );
    }

    final analysis = analyze;
    if (analysis != null && analysis.exitCode != 0) {
      return _firstLine(
        analysis.stdout.isNotEmpty ? analysis.stdout : analysis.stderr,
        'dart analyze exited ${analysis.exitCode}',
      );
    }
    return 'passed';
  }

  /// The analyzer's own progress and summary lines, which are not diagnostics:
  /// `dart analyze` prints `Analyzing <dir>...` before the findings and
  /// `1 issue found.` after them, so quoting the first stdout line verbatim
  /// would report the progress line instead of the defect.
  static final RegExp _analyzerPreamble = RegExp(
    r'^(Analyzing\b.*\.\.\.|\d+ issues? found\.?|No issues found!?)$',
  );

  static String _firstLine(String text, String fallback) {
    String? firstLine;
    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      firstLine ??= trimmed;
      if (!_analyzerPreamble.hasMatch(trimmed)) return trimmed;
    }
    return firstLine ?? fallback;
  }

  static String _durationText(Duration duration) =>
      duration.inMilliseconds < 1000
      ? '${duration.inMilliseconds}ms'
      : '${duration.inSeconds}s';
}

/// Every fixture's outcome, ordered by fixture name.
///
/// The order is imposed here, not inherited from completion order, so a test
/// log is byte-identical across runs however the pool schedules the fixtures
/// (`zuraffa_codegen#160`).
final class CompilesCleanReport {
  CompilesCleanReport(List<CompilesCleanOutcome> outcomes)
    : outcomes = List<CompilesCleanOutcome>.unmodifiable(
        List<CompilesCleanOutcome>.of(outcomes)..sort(
          (CompilesCleanOutcome a, CompilesCleanOutcome b) =>
              a.name.compareTo(b.name),
        ),
      );

  /// Every outcome, sorted by fixture name.
  final List<CompilesCleanOutcome> outcomes;

  /// The fixtures that failed, in the same deterministic order.
  List<CompilesCleanOutcome> get failures =>
      List<CompilesCleanOutcome>.unmodifiable(
        outcomes.where((CompilesCleanOutcome outcome) => !outcome.passed),
      );

  /// Whether every fixture passed.
  bool get passed => failures.isEmpty;

  /// The one aggregate report: every failing fixture with its first diagnostic,
  /// sorted by fixture name.
  String describe() {
    final failing = failures;
    if (failing.isEmpty) {
      return 'the compiles-clean gate passed for all ${outcomes.length} '
          'fixture(s)';
    }
    final lines = <String>[
      'the compiles-clean gate failed for ${failing.length} of '
          '${outcomes.length} fixture(s):',
      for (final outcome in failing)
        '  ${outcome.name}: ${outcome.firstDiagnostic}',
    ];
    return lines.join('\n');
  }
}

/// Runs a gate's fixtures through the kernel [ZfaPool], at most [concurrency]
/// of them at a time.
///
/// The bound is the point (`zuraffa_codegen#160`): the fan-out is what makes
/// the compiles-clean suite cheap, and an unbounded one would open one
/// `dart analyze` per fixture at once — on a CI runner that is 40 processes
/// arguing over the same CPU, slower than the serial loop it replaced.
/// [ZfaPool] rather than `package:pool` is deliberate: this package is the
/// kernel's reference consumer, so a kernel primitive that only the kernel's
/// own tests exercise is a primitive nobody has proven.
///
/// Defaults: [defaultConcurrency] (4) and [defaultFixtureTimeout] (120s), both
/// overridable per gate and tunable for CI through
/// [concurrencyVariable] / [timeoutVariable].
final class PooledCompilesCleanGate {
  PooledCompilesCleanGate({
    required this.processes,
    required this.workspace,
    int? concurrency,
    Duration? fixtureTimeout,
  }) : concurrency = concurrency ?? concurrencyFrom(Platform.environment),
       fixtureTimeout = fixtureTimeout ?? timeoutFrom(Platform.environment);

  /// The admission limit when neither the constructor nor the environment pins
  /// one.
  static const int defaultConcurrency = 4;

  /// The environment variable a CI job tunes the admission limit with.
  static const String concurrencyVariable = 'ZCG_COMPILES_CLEAN_CONCURRENCY';

  /// The environment variable a CI job tunes the per-fixture budget with.
  static const String timeoutVariable = 'ZCG_COMPILES_CLEAN_TIMEOUT_SECONDS';

  /// How long one fixture may take when neither the constructor nor the
  /// environment pins a budget.
  static const Duration defaultFixtureTimeout = Duration(seconds: 120);

  /// The one process seam every child goes through.
  final ZfaProcessManager processes;

  /// Where the fixture projects are written — one directory per fixture.
  final Directory workspace;

  /// How many fixtures may be in flight at once.
  final int concurrency;

  /// How long one fixture may take before its slot is released and the fixture
  /// is reported as timed out.
  final Duration fixtureTimeout;

  /// Reads [concurrencyVariable] out of [environment], falling back to
  /// [defaultConcurrency] when it is absent, unparseable or not positive.
  static int concurrencyFrom(Map<String, String> environment) {
    final parsed = int.tryParse(
      (environment[concurrencyVariable] ?? '').trim(),
    );
    return parsed != null && parsed > 0 ? parsed : defaultConcurrency;
  }

  /// Reads [timeoutVariable] (seconds) out of [environment], falling back to
  /// [defaultFixtureTimeout] when it is absent, unparseable or not positive.
  static Duration timeoutFrom(Map<String, String> environment) {
    final parsed = int.tryParse((environment[timeoutVariable] ?? '').trim());
    return parsed != null && parsed > 0
        ? Duration(seconds: parsed)
        : defaultFixtureTimeout;
  }

  /// Runs every fixture through the pool and reports all of them.
  ///
  /// Never throws for a fixture's own failure: a failed `pub get`, a failed
  /// `analyze`, an unstartable child and an expired budget are all outcomes.
  Future<CompilesCleanReport> run(List<CompilesCleanFixture> fixtures) async {
    final pool = ZfaPool(concurrency);
    try {
      final outcomes = await Future.wait<CompilesCleanOutcome>([
        for (final fixture in fixtures)
          pool.withResource(() => _runFixture(fixture)),
      ]);
      return CompilesCleanReport(outcomes);
    } finally {
      await pool.close();
    }
  }

  Future<CompilesCleanOutcome> _runFixture(CompilesCleanFixture fixture) async {
    final stopwatch = Stopwatch()..start();
    final project = Directory(
      '${workspace.path}/${_directoryName(fixture.name)}',
    );
    ZfaProcessResult? pubGet;
    ZfaProcessResult? analyze;

    try {
      await _withinBudget(() async {
        _materialize(project, fixture.files);
        pubGet = await processes.run(
          Platform.resolvedExecutable,
          const <String>['pub', 'get'],
          workingDirectory: project.path,
          environment: _pubEnvironment(),
        );
        if (pubGet!.exitCode != 0) return;
        analyze = await processes.run(
          Platform.resolvedExecutable,
          const <String>['analyze'],
          workingDirectory: project.path,
        );
      });
    } on TimeoutException {
      return CompilesCleanOutcome(
        name: fixture.name,
        project: project.path,
        pubGet: pubGet,
        analyze: analyze,
        timeout: fixtureTimeout,
        elapsed: stopwatch.elapsed,
      );
    } on Object catch (error) {
      return CompilesCleanOutcome(
        name: fixture.name,
        project: project.path,
        pubGet: pubGet,
        analyze: analyze,
        error: '$error',
        elapsed: stopwatch.elapsed,
      );
    }

    return CompilesCleanOutcome(
      name: fixture.name,
      project: project.path,
      pubGet: pubGet,
      analyze: analyze,
      elapsed: stopwatch.elapsed,
    );
  }

  Future<void> _withinBudget(Future<void> Function() body) =>
      body().timeout(fixtureTimeout);

  void _materialize(Directory project, Map<String, String> files) {
    for (final entry in files.entries) {
      final file = File('${project.path}/${entry.key}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
  }

  /// The fixture packages resolve against the same pub cache as this suite —
  /// CI's cache is warm, and a cold one would re-download every transitive
  /// dependency per fixture.
  Map<String, String> _pubEnvironment() {
    final pubCache = Platform.environment['PUB_CACHE'];
    return {if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache};
  }

  /// One directory per fixture, derived from its name: two fixtures may not
  /// share a project, and a name may not escape the workspace.
  static String _directoryName(String name) {
    final sanitized = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '-');
    return sanitized.isEmpty ? 'fixture' : sanitized;
  }
}
