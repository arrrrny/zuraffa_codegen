import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/context/progress_reporter.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';

/// Records every report so a test can assert what the session emitted.
class RecordingProgressReporter implements ProgressReporter {
  final List<ProgressReport> reports = [];

  @override
  void report(ProgressReport report) => reports.add(report);

  @override
  void started(String message, int totalSteps) =>
      report(ProgressReport.started(message, totalSteps));

  @override
  void update(String currentStep) => report(ProgressReport.info(currentStep));

  @override
  void completed() => report(const ProgressReport.completed());

  @override
  void failed(String error) => report(ProgressReport.failed(error));

  @override
  void warning(String message) => report(ProgressReport.warning(message));

  @override
  void info(String message) => report(ProgressReport.info(message));
}

void main() {
  test('create() defaults to a dry-run-off, non-verbose session', () {
    final context = GenerationContext.create(fileSystem: InMemoryFileSystem());
    expect(context.dryRun, isFalse);
    expect(context.force, isFalse);
    expect(context.verbose, isFalse);
    expect(context.outputDir, 'lib/src');
    expect(context.progress, isA<NullProgressReporter>());
    expect(context.store, isA<ContextStore>());
  });

  test('create() wires a console reporter when verbose', () {
    final context = GenerationContext.create(
      options: const GenerationOptions(verbose: true),
      fileSystem: InMemoryFileSystem(),
    );
    expect(context.progress, isA<ConsoleProgressReporter>());
  });

  test('create() keeps an injected reporter and store', () {
    final reporter = RecordingProgressReporter();
    final store = ContextStore()..set('k', 1);
    final context = GenerationContext.create(
      fileSystem: InMemoryFileSystem(),
      store: store,
      progress: reporter,
    );

    expect(context.progress, same(reporter));
    expect(context.store, same(store));
  });

  test('the option flags are surfaced on the context', () {
    final context = GenerationContext.create(
      options: const GenerationOptions(
        outputDir: 'lib/generated',
        dryRun: true,
        force: true,
        verbose: true,
      ),
      fileSystem: InMemoryFileSystem(),
    );

    expect(context.outputDir, 'lib/generated');
    expect(context.dryRun, isTrue);
    expect(context.force, isTrue);
    expect(context.verbose, isTrue);
  });

  test('create() without a filesystem builds the default one', () {
    final context = GenerationContext.create();
    expect(context.fileSystem, isA<DefaultFileSystem>());
  });

  test('a session can report progress through the seam', () {
    final reporter = RecordingProgressReporter();
    GenerationContext.create(
      fileSystem: InMemoryFileSystem(),
      progress: reporter,
    ).progress.started('generate', 2);

    expect(reporter.reports.single.event, ProgressEvent.started);
  });
}
