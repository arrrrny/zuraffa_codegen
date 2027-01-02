import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The release must compile when `zuraffa_core` re-exports
/// `zorphy_annotation`'s `Field` unqualified — the resolution
/// `dart pub global activate zuraffa_codegen` picks: the newest core that
/// resolves with the enforced `zorphy_annotation ^5.0.0` (#881, #1746, #2691).
///
/// Under that core the umbrella stops hiding `Field` (dev.72 hides it, #2618),
/// so every library importing both `package:code_builder` and
/// `package:zuraffa_core` and using the code_builder builder `Field(` becomes
/// an ambiguous import and the package does not compile. The repo's committed
/// lock pins zuraffa_core dev.72, whose umbrella hides `Field`, so the repo's
/// own `dart analyze` stays green while a release activated against dev.80
/// does not — the bug the issue reproduced via `dart pub global activate`.
///
/// The fixture is a throwaway copy of this package with the lock kept and only
/// `zuraffa_core` overridden to 8.0.0-dev.80, so no other dependency drifts
/// and the only difference from the repo's green tree is the core a release
/// actually resolves on activation.
void main() {
  test(
    'the package compiles under zuraffa_core 8.0.0-dev.80 (the 5.0.0 line), '
    'where the 3.x Field-reexport ambiguity is superseded by ZorphyDescriptorField',
    timeout: const Timeout(Duration(minutes: 5)),
    () async {
      final repo = Directory.current;
      final work = await Directory.systemTemp.createTemp(
        'zuraffa_codegen_field_reexport_',
      );
      addTearDown(() async {
        if (work.existsSync()) await work.delete(recursive: true);
      });

      // Copy the build inputs (no .git/.dart_tool/build/coverage) and pin only
      // zuraffa_core to dev.80 through an override; the lock keeps every other
      // dependency at the repo's resolved versions.
      for (final entry in [
        'pubspec.yaml',
        'pubspec.lock',
        'analysis_options.yaml',
      ]) {
        final src = File(p.join(repo.path, entry));
        expect(
          src.existsSync(),
          isTrue,
          reason: 'missing $entry in the package root',
        );
        await File(p.join(work.path, entry))
            .writeAsString(src.readAsStringSync());
      }
      await _copyDir(p.join(repo.path, 'lib'), p.join(work.path, 'lib'));
      final bin = p.join(repo.path, 'bin');
      if (Directory(bin).existsSync()) {
        await _copyDir(bin, p.join(work.path, 'bin'));
      }

      await File(p.join(work.path, 'pubspec_overrides.yaml')).writeAsString(
        'dependency_overrides:\n'
        '  zuraffa_core: 8.0.0-dev.80\n',
      );

      final pubGet = await _run(work, ['pub', 'get']);
      expect(
        pubGet.exitCode,
        0,
        reason:
            'dart pub get failed in the dev.80 fixture:\n'
            '${pubGet.stdout}\n${pubGet.stderr}',
      );

      final analyze = await _run(work, ['analyze', 'lib', 'bin']);
      expect(
        analyze.exitCode,
        0,
        reason:
            'the package does not compile under zuraffa_core '
            '8.0.0-dev.80, which re-exports zorphy_annotation\'s Field '
            'unqualified and collides with code_builder.Field '
            '(#2691):\n${_firstDiagnostics(analyze)}',
      );
    },
  );
}

Future<ProcessResult> _run(Directory cwd, List<String> args) =>
    Process.run('dart', args, workingDirectory: cwd.path);

/// Copies [from] (recursively) into [to], creating [to] when absent.
Future<void> _copyDir(String from, String to) async {
  final src = Directory(from);
  expect(src.existsSync(), isTrue, reason: 'missing directory $from');
  await Directory(to).create(recursive: true);
  await for (final entity in src.list(recursive: true)) {
    final target = p.join(to, p.relative(entity.path, from: from));
    if (entity is File) {
      await File(target).parent.create(recursive: true);
      await File(entity.path).copy(target);
    } else if (entity is Directory) {
      await Directory(target).create(recursive: true);
    }
  }
}

/// The analyzer's diagnostics, without its `Analyzing...` preamble lines.
String _firstDiagnostics(ProcessResult result) {
  final lines = ('${result.stdout}\n${result.stderr}')
      .split('\n')
      .where((l) => l.trim().isNotEmpty && !l.trim().startsWith('Analyzing'))
      .toList();
  return lines.take(40).join('\n');
}
