import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';
import 'package:zuraffa_codegen/src/make/dda_make_plugin.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

/// One consumer durable task: the first phase takes the task's intent type and
/// every phase takes the [ZfaPhaseRuntime] it may renew its lease through.
const _scrapePage = '''
@ZfaDurableTask(
  name: 'ScrapePage',
  version: 2,
  identity: [#target, #refreshKey],
)
final class ScrapePageTask {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchPhaseOutput, AppFailure>> fetch(
    ScrapePageIntent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(name: 'parse')
  Future<Result<ParsedPage, AppFailure>> parse(
    FetchPhaseOutput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

/// A routed view: a valid DDA annotation this single-emitter step does not own.
const _homeView = '''
@ZfaRoute(path: '/home')
final class HomeView {}
''';

GenerationContext _context(InMemoryFileSystem fs) => GenerationContext(
  fileSystem: fs,
  store: ContextStore(),
  options: const GenerationOptions(outputDir: 'lib/src'),
);

void main() {
  group('DdaMakePlugin', () {
    test('runs the durable emitter over the tree, output beside the source', () async {
      final fs = InMemoryFileSystem()
        ..seed('lib/src/domain/tasks/scrape_page.dart', _scrapePage);
      final plugin = DdaMakePlugin(plugin: DurableDdaPlugin());

      final plan = await plugin.plan(_context(fs));

      expect(plugin.id, 'dda.durable');
      expect(plan.operations, hasLength(1));
      final operation = plan.operations.single;
      expect(
        operation.path,
        'lib/src/domain/tasks/scrape_page_usecase.dart',
        reason: 'the use case is colocated beside its declaration',
      );
      final source = operation.content!;
      expect(source, contains('final class ScrapePageUseCase'));
      // Intent-typed phase 0: the task is parameterized by the first phase's
      // input type, and its final output is the last phase's committed type.
      expect(
        source,
        contains('extends ZfaDurableUseCase<ScrapePageIntent, ParsedPage>'),
      );
      // The phase body receives the runtime, so it can renew the lease itself.
      expect(source, contains('scrapePageTask.fetch(stepInput, runtime)'));
    });

    test(
      'a rooted filesystem plans the colocated path against the root, not cwd',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_dda_durable_');
        addTearDown(() => temp.deleteSync(recursive: true));
        File(p.join(temp.path, 'lib/src/domain/tasks/scrape_page.dart'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(_scrapePage);
        final context = GenerationContext(
          fileSystem: DefaultFileSystem(root: temp.path),
          store: ContextStore(),
          options: const GenerationOptions(outputDir: 'lib/src'),
        );

        final plan = await DdaMakePlugin(plugin: DurableDdaPlugin())
            .plan(context);

        expect(
          plan.operations.single.path,
          'lib/src/domain/tasks/scrape_page_usecase.dart',
          reason:
              'a listed origin is absolute, so the output directory it is '
              'made relative to is resolved against the same root',
        );
      },
    );

    test(
      'another DDA plugin\'s annotation is not reported as undispatched',
      () async {
        final fs = InMemoryFileSystem()
          ..seed('lib/src/domain/tasks/scrape_page.dart', _scrapePage)
          ..seed('lib/src/presentation/home_view.dart', _homeView);

        final plan = await DdaMakePlugin(plugin: DurableDdaPlugin())
            .plan(_context(fs));

        expect(
          plan.diagnostics.where((line) => line.contains('undispatched')),
          isEmpty,
          reason:
              'a healthy tree carries other plugins\' annotations; this step '
              'runs one emitter, so that is expected, not a diagnostic: '
              '${plan.diagnostics}',
        );
      },
    );

    test('a tree with no annotated declaration is a declared no-op', () async {
      final plugin = DdaMakePlugin(plugin: DurableDdaPlugin());

      final plan = await plugin.plan(_context(InMemoryFileSystem()));

      expect(plan.operations, isEmpty);
      expect(plan.allowEmptyReason, contains('@ZfaDurableTask'));
    });

    test('a dda.durable step resolves through the make wiring', () {
      expect(
        pluginFromStep(const MakeStep(plugin: 'dda.durable')).id,
        'dda.durable',
      );
      expect(
        () => pluginFromStep(
          const MakeStep(plugin: 'dda.durable', target: 'ScrapePage'),
        ),
        throwsA(isA<CliUsageException>()),
      );
      // The step honors no spec key, so a payload is refused like a target:
      // accepting it would make the run green while doing nothing it asked.
      expect(
        () => pluginFromStep(
          const MakeStep(
            plugin: 'dda.durable',
            spec: {'outputRoot': 'lib/features'},
          ),
        ),
        throwsA(isA<CliUsageException>()),
      );
    });

    test(
      'zfa make dda.durable writes the use case beside the declaration',
      () async {
        final temp = Directory.systemTemp.createTempSync('zfa_dda_durable_');
        addTearDown(() => temp.deleteSync(recursive: true));
        File(p.join(temp.path, 'pubspec.yaml'))
            .writeAsStringSync('name: durable_consumer\n');
        File(p.join(temp.path, 'lib/src/domain/tasks/scrape_page.dart'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(_scrapePage);

        final outcome = await runMake(
          steps: const [MakeStep(plugin: 'dda.durable')],
          root: temp.path,
        );

        expect(
          outcome.exitCode,
          0,
          reason: <String>[...outcome.lines, ...outcome.diagnostics].join('\n'),
        );
        final emitted = File(
          p.join(temp.path, 'lib/src/domain/tasks/scrape_page_usecase.dart'),
        );
        expect(emitted.existsSync(), isTrue);
        expect(
          emitted.readAsStringSync(),
          contains('final class ScrapePageUseCase'),
        );
      },
    );
  });
}
