import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The `tool/mutation_gate.dart` CLI, driven as a real process.
///
/// Pins the ratified exit protocol ([ExitProtocol]: usage == 2, the legacy
/// `64` is not a usage code) for the tool's usage-error path: an invocation
/// that is not `--check-tdd-pairing` must exit 2 with the usage line.
void main() {
  test('exits 2 (ExitProtocol.usage) on a usage error', () async {
    final result = await Process.run(Platform.resolvedExecutable, [
      'run',
      'tool/mutation_gate.dart',
      '--not-a-real-flag',
    ], workingDirectory: p.current);

    expect(
      result.exitCode,
      2,
      reason: 'usage errors exit 2 (ExitProtocol.usage), not the legacy 64',
    );
    expect(result.stderr, contains('usage: mutation_gate'));
  });
}
