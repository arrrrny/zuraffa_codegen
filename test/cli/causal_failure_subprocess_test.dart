import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

import '../support/package_root.dart';

/// The real `bin/zfa.dart` entrypoint, driven as a subprocess (issue #164).
///
/// The in-process tests pin the funnel's formatting; this one pins that the
/// entrypoint actually wraps the run in `Chain.capture`, so a real binary
/// prints a causal chain too, and that the `--> fix:` contract survives a real
/// process boundary.
void main() {
  late Directory scratch;

  setUp(() {
    scratch = Directory.systemTemp.createTempSync('zfa_causal_subprocess_');
  });

  tearDown(() {
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  Future<ProcessResult> runZfa(List<String> args) {
    final root = packageRoot();
    return Process.run(Platform.resolvedExecutable, [
      p.join(root.path, 'bin', 'zfa.dart'),
      ...args,
    ], workingDirectory: root.path);
  }

  List<String> nonEmptyLines(Object? text) => const LineSplitter()
      .convert(text! as String)
      .where((line) => line.trim().isNotEmpty)
      .toList();

  test(
    'an unexpected failure prints a chain and ends with the fix line',
    () async {
      // A regular file where a directory is required: `zfa init` writes under
      // its `-C <dir>`, so this is a deterministic FileSystemException from a
      // real command path, not a synthetic throw.
      final blocker = File(p.join(scratch.path, 'not-a-dir'))
        ..writeAsStringSync('x');

      final result = await runZfa(['init', 'probeapp', '-C', blocker.path]);

      expect(result.exitCode, ExitProtocol.failure);
      final stderrText = result.stderr as String;
      expect(stderrText, contains('FileSystemException'));
      expect(
        stderrText,
        contains('asynchronous gap'),
        reason: 'the entrypoint must run inside Chain.capture',
      );
      expect(stderrText, contains('zfa.dart'));
      expect(nonEmptyLines(stderrText).last, startsWith('--> fix:'));
    },
    // Cold-start: the subprocess JIT-compiles bin/zfa.dart (a large app). It
    // passes on an idle box in ~1m36s, but the 3-min cap is exceeded when the
    // full `dart test -j 2` suite saturates both cores under parallel load
    // (isolated run: passed in 1m36s; under -j 2 it timed out at 3 min).
    // The cap is a wall-clock limit, not an assertion: the contract (exit
    // failure, the causal chain, the trailing `--> fix:` line) is asserted
    // above and is unchanged. 6 min gives the cold start headroom under -j 2
    // while still failing a genuine hang.
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
