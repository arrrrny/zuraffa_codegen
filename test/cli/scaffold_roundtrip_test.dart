import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/init_command.dart';
import 'package:zuraffa_codegen/src/cli/scaffold.dart';
import 'package:zuraffa_codegen/src/make/make_chain.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

import '../support/fake_zfa_process_manager.dart';
import '../support/file_matchers.dart';

/// Issue #131 acceptance: `zfa make --all --from chain.yaml` reproduces the
/// seeded tree byte-for-byte.
///
/// `zfa init` seeds `lib/src/domain/` through the SAME make path the replay
/// uses, so this test scaffolds an app (fake toolchain — no pub get / build),
/// then replays its own `chain.yaml` into a fresh directory and asserts every
/// generated domain file is byte-identical.
void main() {
  test('make --from chain.yaml reproduces the seeded domain tree', () async {
    final temp = Directory.systemTemp.createTempSync('zfa_roundtrip_');
    addTearDown(() => temp.deleteSync(recursive: true));

    // 1. Scaffold with a fake toolchain (writes files + seeds domain via make).
    final initOut = StringBuffer();
    final initErr = StringBuffer();
    final code = await initCommand(processManager: fakeNoopToolchain()).run([
      'demo_app',
    ], CliRunContext(stdout: initOut, stderr: initErr, cwd: temp.path));
    expect(code, 0, reason: 'init failed:\n$initErr');

    final appDir = Directory('${temp.path}/demo_app');
    final chainFile = File('${appDir.path}/chain.yaml');
    expect(chainFile, isFile);

    // 2. Replay the app's own chain.yaml into a fresh directory.
    final replayDir = Directory('${temp.path}/replay')
      ..createSync(recursive: true);
    final steps = parseChainFile(chainFile);
    final outcome = await runMake(steps: steps, root: replayDir.path);
    expect(outcome.exitCode, 0, reason: outcome.lines.join('\n'));

    // 3. Every seeded domain file is byte-identical to the replay.
    final seeded = <File>[
      File('${appDir.path}/lib/src/domain/entities/workout/workout.dart'),
      File(
        '${appDir.path}/lib/src/domain/repositories/workout_repository.dart',
      ),
    ];
    for (final file in seeded) {
      expect(file, isFile, reason: 'missing ${file.path}');
      final relative = file.path.substring(appDir.path.length + 1);
      final replayed = File('${replayDir.path}/$relative');
      expect(
        replayed.readAsStringSync(),
        file.readAsStringSync(),
        reason: '$relative must be byte-identical after replay',
      );
    }

    // The chain the scaffold wrote is exactly the seed chain.
    expect(chainFile.readAsStringSync(), seedChainYaml);
  });
}

/// A no-op toolchain runner: init's pub get / build_runner succeed without
/// touching the real Dart toolchain.
FakeZfaProcessManager fakeNoopToolchain() => FakeZfaProcessManager(
  onRun: (executable, arguments, workingDirectory) async => ZfaProcessResult(
    exitCode: 0,
    stdout: 'fake ${[executable, ...arguments].join(' ')}',
  ),
);
