import 'dart:io';

import 'package:test/test.dart';

/// AC of issue #35 / ZCG-001: 100% `package:code_builder`, zero `StringBuffer`
/// Dart code generation (inherited from the zorphy constitution).
///
/// The guard is precise about what "code generation" means: a file that emits
/// Dart through `package:code_builder` (an emitter) must build its output with
/// `code_builder`'s `Spec`/` DartEmitter` machinery, never by concatenating
/// source text into a `StringBuffer`. A non-emitter that happens to use a
/// `StringBuffer` for an unrelated purpose (e.g. the `tdd_verify` command
/// tokenizer) is not code generation and is not flagged.
void main() {
  test('no code_builder emitter uses StringBuffer to build Dart source', () {
    final libDir = Directory('lib');
    expect(libDir.existsSync(), isTrue, reason: 'lib/ must exist');

    final codeBuilderImport = RegExp(
      r'''(?:import|export)\s+[^;]*['"]package:code_builder/''',
    );

    final offenders = <String>[];
    for (final entity in libDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = entity.readAsStringSync();
      if (!codeBuilderImport.hasMatch(source)) continue;
      if (source.contains('StringBuffer')) offenders.add(entity.path);
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'these code_builder emitters build Dart with a StringBuffer — emit '
          'through code_builder Specs instead:\n${offenders.join('\n')}',
    );
  });

  test('the guard flags a StringBuffer emitter and ignores a non-emitter', () {
    final codeBuilderImport = RegExp(
      r'''(?:import|export)\s+[^;]*['"]package:code_builder/''',
    );

    const emitterWithBuffer =
        "import 'package:code_builder/code_builder.dart';\n"
        'void f() { final b = StringBuffer(); }';
    const nonEmitterWithBuffer = 'void f() { final b = StringBuffer(); }';
    const emitterWithoutBuffer =
        "import 'package:code_builder/code_builder.dart';\n"
        'void f() { final s = literal(1); }';

    bool isOffender(String src) =>
        codeBuilderImport.hasMatch(src) && src.contains('StringBuffer');

    expect(isOffender(emitterWithBuffer), isTrue);
    expect(isOffender(nonEmitterWithBuffer), isFalse);
    expect(isOffender(emitterWithoutBuffer), isFalse);
  });
}
