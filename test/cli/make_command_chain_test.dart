import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';

/// `zfa make --from chain.yaml [--all]` — the replayable chain surface
/// (issue #131 / L2-004).
///
/// `--from` loads the steps from a chain file instead of the command line, so
/// `zfa make --all --from chain.yaml` reproduces exactly the tree `zfa init`
/// seeded from the same chain (issue #131 acceptance: byte-for-byte replay).
void main() {
  late StringBuffer out;
  late StringBuffer err;
  late CliRunner runner;
  late Directory temp;

  setUp(() {
    out = StringBuffer();
    err = StringBuffer();
    runner = CliRunner()..add(makeCommand());
    temp = Directory.systemTemp.createTempSync('zfa_make_chain_');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('--from loads the steps from a chain file', () async {
    final chain = File('${temp.path}/chain.yaml')
      ..writeAsStringSync('''
steps:
  - entity:Workout
  - repository:Workout
''');

    final code = await runner.run(
      ['make', '--from', chain.path, '--dry-run', '-C', temp.path],
      out: out,
      err: err,
    );

    expect(code, ExitProtocol.success, reason: 'stderr:\n$err');
    expect(out.toString(), contains('entity:Workout'));
    expect(out.toString(), contains('repository:Workout'));
    expect(
      out.toString(),
      contains('lib/src/domain/entities/workout/workout.dart'),
    );
  });

  test('--all is accepted and keeps the capability closure on', () async {
    final chain = File('${temp.path}/chain.yaml')
      ..writeAsStringSync('''
steps:
  - repository:Workout
''');

    final code = await runner.run(
      ['make', '--all', '--from', chain.path, '--dry-run', '-C', temp.path],
      out: out,
      err: err,
    );

    expect(code, ExitProtocol.success, reason: 'stderr:\n$err');
    expect(
      out.toString(),
      contains('lib/src/domain/entities/workout/workout.dart'),
      reason: '--all must pull the entity the repository depends on',
    );
  });

  test('a missing chain file is a usage error', () async {
    final code = await runner.run(
      ['make', '--from', '${temp.path}/nope.yaml', '-C', temp.path],
      out: out,
      err: err,
    );
    expect(code, ExitProtocol.usage);
  });

  test(
    '--from mixed with argv steps is a usage error, not a silent drop',
    () async {
      final chain = File('${temp.path}/chain.yaml')
        ..writeAsStringSync('''
steps:
  - repository:Workout
''');

      final code = await runner.run(
        ['make', 'entity:Workout', '--from', chain.path, '-C', temp.path],
        out: out,
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('--from cannot be combined with argv'));
    },
  );
}
