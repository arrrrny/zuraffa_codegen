import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';

import '../../support/zuraffa_core_gate.dart';

GenerationContext _context(InMemoryFileSystem fs) => GenerationContext(
  fileSystem: fs,
  store: ContextStore(),
  options: const GenerationOptions(outputDir: 'lib/src'),
);

void main() {
  group('BuildPipeline.plan', () {
    test('stages the four output operations without writing', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final plan = await pipeline.plan(_context(fs));

      expect(plan.scanned.single.name, 'UserRepository');
      expect(plan.operations, hasLength(1));
      expect(plan.operations.single.path, 'lib/src/zfa_di.zfa.dart');
      expect(
        fs.files.containsKey('lib/src/zfa_di.zfa.dart'),
        isFalse,
        reason: 'plan must not write',
      );
    });

    test('groups results into one library per output file', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/a.dart',
          '@Repository()\nclass A {\n  final int id;\n  A(this.id);\n}\n'
              '@ZfaRoute(path: \'/a\')\nclass B {\n  final int id;\n  B(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final plan = await pipeline.plan(_context(fs));

      expect(
        plan.outputs.keys,
        containsAll(<String>['zfa_di.zfa.dart', 'zfa_routes.zfa.dart']),
      );
      expect(plan.outputs['zfa_di.zfa.dart'], contains('ADiBinding'));
      expect(plan.outputs['zfa_routes.zfa.dart'], contains('BRoute'));
    });
  });

  group('BuildPipeline.run', () {
    test('commits every generated file through the transaction', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/user.dart',
          '@Repository()\nclass UserRepository {\n'
              '  final int id;\n  UserRepository(this.id);\n}\n',
        );
      final pipeline = BuildPipeline();

      final result = await pipeline.run(_context(fs));

      expect(result.success, isTrue);
      expect(fs.files.containsKey('lib/src/zfa_di.zfa.dart'), isTrue);
      expect(
        fs.files['lib/src/zfa_di.zfa.dart'],
        contains('UserRepositoryDiBinding'),
      );
    });

    test('a second run is byte-identical (deterministic output)', () async {
      final seed =
          '@Repository()\nclass UserRepository {\n'
          '  final int id;\n  UserRepository(this.id);\n}\n';
      final firstFs = InMemoryFileSystem()..seed('lib/src/user.dart', seed);
      final secondFs = InMemoryFileSystem()..seed('lib/src/user.dart', seed);

      await BuildPipeline().run(_context(firstFs));
      await BuildPipeline().run(_context(secondFs));

      expect(
        secondFs.files['lib/src/zfa_di.zfa.dart'],
        firstFs.files['lib/src/zfa_di.zfa.dart'],
      );
    });

    test('a source with no DDA annotations writes nothing', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/plain.dart',
          'class Plain {\n  final int id;\n'
              '  Plain(this.id);\n}\n',
        );

      final result = await BuildPipeline().run(_context(fs));

      expect(result.success, isTrue);
      expect(fs.files.keys.where((k) => k.endsWith('.g.dart')), isEmpty);
    });
  });

  group('issue #2139 — session-relative companion operations', () {
    // A durable task with a private phase method: the durable emitter appends
    // a same-library wrapper to the annotated source, and under a rooted
    // DefaultFileSystem the scanner reports that origin as an absolute OS path.
    // The pipeline must plan it session-relative so `--check` cannot escape the
    // sandbox and a commit cannot rewrite the live file.
    const taskSource = '''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class FetchIn implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const FetchIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
  String intentDigest() => ZorphyIntentDigest.compute('FetchIn', toWire());
  static ZorphyBoundaryResult<FetchIn> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<FetchIn>(FetchIn(id: wire['id']! as String));
}

final class FetchOut {
  const FetchOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<FetchOut> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<FetchOut>(FetchOut(value: wire['value']! as String));
}

@ZfaDurableTask(name: 'PrivateTask', version: 1, identity: [#id])
class PrivateTask {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchOut, AppFailure>> _fetch(
    FetchIn input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(name: 'parse')
  Future<Result<FetchOut, AppFailure>> _parse(
    FetchOut input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

    /// The runtime closure of `zuraffa_core`, so the rooted fixture resolves the
    /// kernel packages inside its own root instead of reading the pub cache (which
    /// a rooted filesystem confines and would refuse).
    const kernelClosure = <String>[
      'zuraffa_core',
      'zorphy_annotation',
      'meta',
      'logging',
      'sqlite3',
    ];

    /// Copies [from] into [to] (files and directories), preserving content.
    Future<void> copyTree(String from, String to) async {
      final entity = FileSystemEntity.typeSync(from);
      if (entity == FileSystemEntityType.directory) {
        await Directory(to).create(recursive: true);
        await for (final child in Directory(from).list(followLinks: false)) {
          await copyTree(child.path, p.join(to, p.basename(child.path)));
        }
      } else if (entity == FileSystemEntityType.file) {
        await File(to).parent.create(recursive: true);
        await File(from).copy(to);
      }
    }

    /// Builds a self-contained rooted project: `lib/task.dart` plus the kernel
    /// packages copied in beside it, with a relative package_config so a rooted
    /// [DefaultFileSystem] resolves them inside the root.
    Future<Directory> project() async {
      final root = await Directory.systemTemp.createTemp('issue2139_');
      // Note: the repo's analysis_options.yaml is copied into the fixture root
      // when present. The pinned kernel version drops the redundant
      // `zorphy_annotation` import (zuraffa_core re-exports it), so the copy
      // stays clean under --fatal-infos. Default lints still prove the planned
      // files compile and the check does not write the live file; the path
      // fix is what this test isolates.
      final options = File('analysis_options.yaml');
      if (options.existsSync()) {
        File(p.join(root.path, 'analysis_options.yaml'))
            .writeAsStringSync(options.readAsStringSync());
      }
      // The repo's package config, with every kernel entry re-pointed at an
      // in-root copy: the rooted fixture must not read the pub cache.
      final repoConfig = jsonDecode(
        File('.dart_tool/package_config.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final byName = <String, Map<String, Object?>>{
        for (final entry
            in (repoConfig['packages'] as List).cast<Map<String, Object?>>())
          entry['name'] as String: entry,
      };
      final configEntries = <Map<String, Object?>>[
        {'name': 'append_fixture', 'rootUri': '../', 'packageUri': 'lib/'},
      ];
      for (final name in kernelClosure) {
        final realRoot = p.fromUri(byName[name]!['rootUri'] as String);
        final copied = p.join('packages', name);
        await Directory(p.join(root.path, copied)).create(recursive: true);
        await copyTree(realRoot, p.join(root.path, copied));
        configEntries.add({
          'name': name,
          'rootUri': '../$copied/',
          'packageUri': 'lib/',
        });
      }
      final dartTool = Directory(p.join(root.path, '.dart_tool'))
        ..createSync(recursive: true);
      File(p.join(dartTool.path, 'package_config.json')).writeAsStringSync(
        const JsonEncoder.withIndent('  ')
            .convert({'configVersion': 2, 'packages': configEntries}),
      );
      File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
        'name: append_fixture\nenvironment:\n  sdk: ^3.0.0\n',
      );
      // Pin the kernel version so the emitter drops its redundant
      // `zorphy_annotation` import (dev.68+ re-exports the surface) and the
      // sandbox analyze stays clean — the repo's own compiles-clean gate does
      // the same via `coreVersion`.
      File(p.join(root.path, 'pubspec.lock')).writeAsStringSync(
        'packages:\n'
        '  zuraffa_core:\n'
        '    dependency: "direct main"\n'
        '    version: "${resolvedCoreVersion()}"\n'
        'version: 1\n',
      );
      Directory(p.join(root.path, 'lib')).createSync();
      File(p.join(root.path, 'lib', 'task.dart')).writeAsStringSync(taskSource);
      return root;
    }

    GenerationContext rootedContext(DefaultFileSystem fs) => GenerationContext(
      fileSystem: fs,
      store: ContextStore(),
      options: const GenerationOptions(outputDir: 'lib'),
    );

    test('a rooted plan emits every operation session-relative', () async {
      final root = await project();
      addTearDown(() => root.delete(recursive: true));

      final plan = await BuildPipeline().plan(
        rootedContext(DefaultFileSystem(root: root.path)),
      );

      for (final operation in plan.operations) {
        expect(
          p.isAbsolute(operation.path),
          isFalse,
          reason:
              'operation ${operation.path} must be session-relative, not '
              'an absolute OS path (issue #2139)',
        );
      }
      final append = plan.operations.singleWhere(
        (o) => o.type == FileOperationType.append,
      );
      expect(append.path, 'lib/task.dart');
      expect(append.content, contains('zfaPrivateTask_fetch('));
      expect(append.content, contains('zfaPrivateTask_parse('));
      expect(append.previousContent, taskSource);
    });

    test('runCheckSandbox never writes the live source file', () async {
      final root = await project();
      addTearDown(() => root.delete(recursive: true));
      final live = File(p.join(root.path, 'lib', 'task.dart'));
      final before = live.readAsStringSync();

      final plan = await BuildPipeline().plan(
        rootedContext(DefaultFileSystem(root: root.path)),
      );
      final outcome = await runCheckSandbox(
        root: root.path,
        operations: plan.operations,
      );

      expect(
        live.readAsStringSync(),
        before,
        reason: '--check must never overwrite the live user file',
      );
      expect(outcome.ok, isTrue, reason: outcome.report);
    });
  });

  group('issue 2214 — duplicate top-level spec names', () {
    test('same-named classes in different subdirectories into one output '
        'file throw ZfaMisuseError naming both origins', () async {
      final fs = InMemoryFileSystem()
        ..seed(
          'lib/src/a/home_view.dart',
          "@ZfaRoute(path: '/a')\n"
              'class HomeView {\n  final int id;\n  HomeView(this.id);\n}\n',
        )
        ..seed(
          'lib/src/b/home_view.dart',
          "@ZfaRoute(path: '/b')\n"
              'class HomeView {\n  final int id;\n  HomeView(this.id);\n}\n',
        );

      await expectLater(
        BuildPipeline().plan(_context(fs)),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.toString(),
            'message',
            allOf(
              contains('HomeView'),
              contains('a/home_view.dart'),
              contains('b/home_view.dart'),
            ),
          ),
        ),
      );
    });
  });
}
