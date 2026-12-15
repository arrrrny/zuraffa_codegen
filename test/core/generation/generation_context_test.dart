import 'dart:io';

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

  group('pubspec facts', () {
    GenerationContext contextWith(String source) => GenerationContext.create(
      fileSystem: InMemoryFileSystem()..seed('pubspec.yaml', source),
    );

    test('pubspec is null when the session has no pubspec', () {
      expect(
        GenerationContext.create(fileSystem: InMemoryFileSystem()).pubspec,
        isNull,
      );
    });

    test('pubspec is the parsed session document', () {
      final pubspec = contextWith('name: browser_core\nversion: 1.2.3\n')
          .pubspec;
      expect(pubspec, isNotNull);
      expect(pubspec!['name'], 'browser_core');
    });

    test('an unreadable pubspec is null', () {
      final temp = Directory.systemTemp.createTempSync('zfa_context_pubspec_');
      addTearDown(() => temp.deleteSync(recursive: true));
      // A directory named pubspec.yaml cannot be read as a file: the session
      // document is absent rather than a throw.
      Directory('${temp.path}/pubspec.yaml').createSync();
      final context = GenerationContext.create(
        fileSystem: DefaultFileSystem(root: temp.path),
      );
      expect(context.pubspec, isNull);
    });

    test('a pubspec that is not a YAML map is null', () {
      expect(contextWith('just a scalar\n').pubspec, isNull);
    });

    test('a pubspec with malformed YAML is null', () {
      // loadYaml throws on an unclosed flow sequence; the session document is
      // absent rather than a throw.
      expect(contextWith('a: [unclosed\n').pubspec, isNull);
    });

    test('packageNameOf reads a string name and nothing else', () {
      expect(
        GenerationContext.packageNameOf(contextWith('name: app\n').pubspec),
        'app',
      );
      expect(
        GenerationContext.packageNameOf(contextWith('version: 1\n').pubspec),
        isNull,
      );
      expect(
        GenerationContext.packageNameOf(contextWith('name: [app]\n').pubspec),
        isNull,
      );
      expect(GenerationContext.packageNameOf(null), isNull);
    });

    test('isFlutterPackage detects the Flutter SDK in dependencies', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\ndependencies:\n  flutter:\n    sdk: flutter\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage detects the Flutter SDK in dev_dependencies', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\ndev_dependencies:\n  flutter:\n    sdk: flutter\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage detects flutter_test in dev_dependencies', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\ndev_dependencies:\n  flutter_test:\n    sdk: flutter\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage detects a top-level flutter section', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\nflutter:\n  plugin:\n    platforms:\n      android:\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage parses YAML, not lines', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\n'
            'dependencies: {flutter: {sdk: flutter}} # pinned\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage keeps scanning past a non-map section', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith(
            'name: app\ndependencies: 5\n'
            'dev_dependencies:\n  flutter:\n    sdk: flutter\n',
          ).pubspec,
        ),
        isTrue,
      );
    });

    test('isFlutterPackage is false for a plain package or no pubspec', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith('name: app\ndependencies:\n  path: ^1.9.0\n').pubspec,
        ),
        isFalse,
      );
      expect(GenerationContext.isFlutterPackage(null), isFalse);
    });

    test('isFlutterPackage is false for a flutter version constraint', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith('name: app\ndependencies:\n  flutter: ^3.0.0\n').pubspec,
        ),
        isFalse,
      );
    });

    test('isFlutterPackage is false for a Flutter SDK other than flutter', () {
      expect(
        GenerationContext.isFlutterPackage(
          contextWith('name: app\ndependencies:\n  flutter:\n    sdk: dart\n')
              .pubspec,
        ),
        isFalse,
      );
    });
  });
}
