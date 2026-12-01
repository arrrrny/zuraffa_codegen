import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';

/// The generator emits 100% `package:code_builder` output — zero `StringBuffer`
/// (inherited from the zorphy constitution; AGENTS.md rule 2).
///
/// The rule is about **emitted output**, so the primary guard asserts on
/// [CodeBuilderFactory.emit]. A separate, narrower check scans `lib/src/core/`
/// for an actual `StringBuffer` *usage* (comments stripped, so documenting the
/// rule beside itself does not trip it) and is anchored to the script location
/// rather than the runner's cwd, so it cannot pass vacuously.
void main() {
  test('CodeBuilderFactory.emit never produces a StringBuffer', () {
    final classSpec = CodeBuilderFactory.buildClass(
      name: 'UserFields',
      abstract: true,
      modifier: ClassModifier.final$,
      fields: [
        CodeBuilderFactory.buildConstField(
          name: 'id',
          type: refer('ZorphyField<User, String>'),
          assignment: Code("ZorphyField<User, String>(name: 'id')"),
        ),
      ],
      methods: [
        CommonPatterns.copyWithMethod(
          returnType: 'User',
          fields: [const PatternField(name: 'id', type: 'String')],
        ),
      ],
    );
    final out = CodeBuilderFactory.emit(classSpec);
    expect(out, isNot(contains('StringBuffer')));
  });

  test('no lib/src/core source uses StringBuffer for code generation', () {
    final coreDir = _coreDir();
    expect(coreDir.existsSync(), isTrue, reason: 'lib/src/core/ must exist');

    final offenders = <String>[];
    final bufferRe = RegExp(r'\bStringBuffer\b');

    for (final entity in coreDir.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final source = _stripComments(entity.readAsStringSync());
      if (bufferRe.hasMatch(source)) offenders.add(entity.path);
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'these lib/src/core files use StringBuffer — emit code with '
          'package:code_builder instead:\n${offenders.join('\n')}',
    );
  });

  test('the scan ignores comments but still catches real usage', () {
    // Prose that documents the rule must not trip the guard.
    expect(
      _stripComments('/// Never use a StringBuffer here.').trim(),
      isEmpty,
    );
    expect(_stripComments('// a StringBuffer in a line comment'), isEmpty);
    expect(
      _stripComments('/* a StringBuffer in a block */'),
      isNot(contains('StringBuffer')),
    );
    // Actual usage survives the strip.
    expect(
      RegExp(
        r'\bStringBuffer\b',
      ).hasMatch(_stripComments('final buf = StringBuffer();')),
      isTrue,
    );
  });
}

/// The `lib/src/core` directory, located by walking up from this script so the
/// scan is independent of the test runner's working directory.
Directory _coreDir() {
  var dir = File.fromUri(Platform.script).absolute.parent;
  while (dir.path != dir.parent.path) {
    final candidate = Directory(
      '${dir.path}${Platform.pathSeparator}lib'
      '${Platform.pathSeparator}src${Platform.pathSeparator}core',
    );
    if (candidate.existsSync()) return candidate;
    dir = dir.parent;
  }
  return Directory(
    '${Directory.current.path}${Platform.pathSeparator}lib'
    '${Platform.pathSeparator}src${Platform.pathSeparator}core',
  );
}

/// Removes line (`//`) and block (`/* */`) comments so a mention of
/// `StringBuffer` in documentation does not register as a usage.
String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');
