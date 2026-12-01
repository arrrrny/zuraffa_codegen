import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

/// AOT executable spawning gate (ZCG-002 / arrrrny/zuraffa#531).
///
/// The generator is invoked through a compiled AOT `ZfaExecutable`, never by
/// spawning the JIT entrypoint `dart bin/zfa.dart`. A `Process.run` /
/// `Process.start` that launches `dart` against `bin/zfa.dart` is a conformance
/// failure: it defeats the AOT contract and reintroduces JIT startup cost.
void main() {
  test('no source under lib/ or bin/ spawns dart bin/zfa.dart (JIT)', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (_spawnsJitZfa(source)) offenders.add(entity.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these sources spawn the JIT entrypoint `dart bin/zfa.dart` instead '
          'of an AOT ZfaExecutable (#531):\n${offenders.join('\n')}',
    );
  });

  test('detector flags a JIT zfa spawn and allows AOT / unrelated spawns', () {
    const jit =
        "void f() { Process.runSync('dart', ['bin/zfa.dart', 'gen']); }";
    expect(_spawnsJitZfa(jit), isTrue, reason: 'must reject a JIT zfa spawn');

    const jitStart =
        "void f() { Process.start('dart', [p.join('bin', 'zfa.dart')]); }";
    expect(
      _spawnsJitZfa(jitStart),
      isTrue,
      reason: 'must reject a path-joined JIT zfa spawn',
    );

    const aot = 'void f() { ZfaExecutable(path).run(args); }';
    expect(_spawnsJitZfa(aot), isFalse, reason: 'must allow AOT spawn');

    const unrelated = "void f() { Process.runSync('git', ['status']); }";
    expect(
      _spawnsJitZfa(unrelated),
      isFalse,
      reason: 'must allow an unrelated process spawn',
    );
  });
}

/// True when [source] contains a `Process.run`/`Process.start` whose argv
/// references `bin/zfa.dart` and whose executable is `dart`.
bool _spawnsJitZfa(String source) {
  final unit = parseString(content: source).unit;
  var found = false;
  void walk(AstNode node) {
    if (node is MethodInvocation &&
        (node.methodName.name == 'run' ||
            node.methodName.name == 'runSync' ||
            node.methodName.name == 'start') &&
        node.target is SimpleIdentifier &&
        (node.target! as SimpleIdentifier).name == 'Process') {
      final argText = node.argumentList.arguments
          .map((a) => a.toString())
          .join(' ');
      if (argText.contains('dart') && _referencesZfaEntry(argText)) {
        found = true;
      }
    }
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(unit);
  return found;
}

final _zfaEntryLiteral = RegExp(r'''['"]bin/zfa\.dart['"]''');
final _zfaEntryJoin = RegExp(
  r'''join\(\s*['"]bin['"]\s*,\s*['"]zfa\.dart['"]''',
);

bool _referencesZfaEntry(String argText) =>
    _zfaEntryLiteral.hasMatch(argText) || _zfaEntryJoin.hasMatch(argText);
