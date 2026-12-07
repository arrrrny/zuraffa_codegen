import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/entity_command.dart';
import 'package:zuraffa_codegen/src/commands/doctor_command.dart';
import 'package:zuraffa_codegen/src/commands/proof_command.dart';
import 'package:zuraffa_codegen/zuraffa_codegen.dart';

import '../support/fake_zfa_process_manager.dart';

/// A staleness probe that never has anything to say.
class _QuietStaleness extends BinaryStaleness {
  @override
  Future<String?> warningFor({String? cwd}) async => null;
}

/// Every registered command must reject an unknown flag with exit `2`
/// (zuraffa_codegen#132).
///
/// The defect this pins: `catalog` and `proof` used to ignore unknown flags, so
/// `zfa proof check --strict` exited `0` although no such flag exists and
/// nothing strict ran. That is a false green in a CI gate, which is why the
/// flag grammar is tested per command rather than once.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zfa_strict_flags_'));
  tearDown(() => temp.deleteSync(recursive: true));

  CliRunner runner() => CliRunner(staleness: _QuietStaleness())
    ..add(catalogCommand(registry: zfaDefaultRegistry()))
    ..add(makeCommand(root: temp.path))
    ..add(proofCommand())
    ..add(doctorCommand())
    ..add(entityCommand())
    ..add(selfHostCommand())
    ..add(verifyCommand(processManager: FakeZfaProcessManager.succeeding()));

  final cases = <String, List<String>>{
    'catalog': ['catalog', '--totally-bogus-flag'],
    'make': ['make', 'entity:Product', '--totally-bogus-flag'],
    // `--strict` used to be the probe here, back when it was an unknown flag
    // (the original #132 false green). It is now the ZFA009 gate, so the row
    // probes with the genuine bogus flag like every other command.
    'proof': ['proof', 'check', '--totally-bogus-flag'],
    'doctor': ['doctor', '--totally-bogus-flag'],
    'entity': [
      'entity',
      'migrate',
      'Product',
      '--from',
      '1',
      '--to',
      '2',
      '--bogus',
    ],
    'verify': ['verify', '--bogus'],
    'self-host': ['self-host', 'verify', '--bogus'],
  };

  for (final entry in cases.entries) {
    test('${entry.key} rejects an unknown flag with exit 2', () async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await runner().run(
        [...entry.value, '-C', temp.path],
        out: out,
        err: err,
      );
      expect(
        code,
        ExitProtocol.usage,
        reason: 'stderr was: $err\nstdout was: $out',
      );
      expect('$err', contains('--> fix:'));
    });
  }

  test('a known flag still runs (no over-rejection)', () async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await runner().run(
      ['make', 'entity:Product', '--dry-run', '--json', '-C', temp.path],
      out: out,
      err: err,
    );
    expect(code, ExitProtocol.success, reason: 'stderr was: $err');
    expect('$out', contains('"operations"'));
  });
}
