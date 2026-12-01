import 'dart:io';

import 'package:test/test.dart';

/// The generator emits 100% `package:code_builder` output — zero `StringBuffer`
/// (inherited from the zorphy constitution; AGENTS.md rule 2).
///
/// This guard fails the build the moment any source under `lib/src/core/`
/// reaches for a `StringBuffer` to assemble generated code, which would
/// reintroduce hand-rolled string emission the code_builder kernel exists to
/// replace.
void main() {
  test('no lib/src/core source uses StringBuffer for code generation', () {
    final coreDir = Directory('lib/src/core');
    expect(coreDir.existsSync(), isTrue, reason: 'lib/src/core/ must exist');

    final offenders = <String>[];
    final bufferRe = RegExp(r'\bStringBuffer\b');

    for (final entity in coreDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      if (bufferRe.hasMatch(source)) {
        offenders.add(entity.path);
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'these lib/src/core files use StringBuffer — emit code with '
          'package:code_builder instead:\n${offenders.join('\n')}',
    );
  });

  test('the guard detects a StringBuffer declaration', () {
    final bufferRe = RegExp(r'\bStringBuffer\b');
    expect(bufferRe.hasMatch('final buf = StringBuffer();'), isTrue);
    expect(bufferRe.hasMatch('final spec = Library();'), isFalse);
  });
}
