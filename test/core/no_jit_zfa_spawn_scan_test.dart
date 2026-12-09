import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

import '../support/file_matchers.dart';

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

  test('only the process seam calls dart:io Process.run/start/runSync', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (entity.path == _processSeamPath) continue;
        final calls = _processSpawnCalls(entity.readAsStringSync());
        if (calls.isEmpty) continue;
        offenders.add('${entity.path}: ${calls.join(' / ')}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'every subprocess goes through the injected ZfaProcessManager '
          '(zuraffa_codegen#159), whose single dart:io site is '
          '$_processSeamPath. These sources call Process.run/start/runSync '
          'directly:\n${offenders.join('\n')}',
    );
  });

  test('the seam scan is not vacuous: the seam itself holds the only sites', () {
    final seam = File(_processSeamPath);
    expect(
      seam,
      isFile,
      reason: 'the process seam must exist at $_processSeamPath',
    );
    final calls = _processSpawnCalls(seam.readAsStringSync());
    expect(
      calls,
      isNotEmpty,
      reason:
          'the seam must actually wrap dart:io Process.run/start/runSync — an '
          'empty seam would make the scan above pass for the wrong reason',
    );
  });

  test('the seam detector reads calls, never emitted-code text', () {
    expect(
      _processSpawnCalls("void f() { Process.runSync('git', ['rev-parse']); }"),
      hasLength(1),
      reason: 'a bare runSync is a call site',
    );
    expect(
      _processSpawnCalls(
        "void f() { io.Process.start('git', ['rev-parse']); }",
      ),
      hasLength(1),
      reason: 'a prefixed io.Process call is a call site too',
    );
    expect(
      _processSpawnCalls(
        "void f() { final body = Code(\"Process.runSync('kill', pid)\"); }",
      ),
      isEmpty,
      reason:
          'an emitter TEMPLATE that spells the text emits Dart for another '
          'package; it is not a call this package makes',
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

    const jitPrefixed =
        "import 'dart:io' as io;\n"
        "void f() { io.Process.runSync('dart', ['bin/zfa.dart', 'gen']); }";
    expect(
      _spawnsJitZfa(jitPrefixed),
      isTrue,
      reason: 'must reject a prefixed io.Process JIT zfa spawn',
    );

    const aot = 'void f() { ZfaExecutable(path).run(args); }';
    expect(_spawnsJitZfa(aot), isFalse, reason: 'must allow AOT spawn');

    const unrelated = "void f() { Process.runSync('git', ['status']); }";
    expect(
      _spawnsJitZfa(unrelated),
      isFalse,
      reason: 'must allow an unrelated process spawn',
    );

    const grepDart =
        "void f() { Process.runSync('git', ['log', '--grep=dart']); }";
    expect(
      _spawnsJitZfa(grepDart),
      isFalse,
      reason: 'must allow an unrelated spawn whose argv merely mentions dart',
    );

    const otherDartScript =
        "void f() { Process.runSync('dart', ['bin/other.dart']); }";
    expect(
      _spawnsJitZfa(otherDartScript),
      isFalse,
      reason: 'must allow a dart spawn that is not the zfa entrypoint',
    );
  });
}

/// The one library allowed to touch `dart:io`'s process spawners.
const String _processSeamPath = 'lib/src/cli/process_manager.dart';

/// Every `Process.run` / `Process.runSync` / `Process.start` **invocation** in
/// [source].
///
/// A syntax-tree read, not a text scan: an emitter building a `Code('''…
/// Process.runSync(…)' '')` template spells those tokens for the package it
/// generates and never calls them here, so a substring match would report a
/// false offender that no refactor could ever clear.
List<String> _processSpawnCalls(String source) {
  final unit = parseString(content: source).unit;
  final found = <String>[];
  void walk(AstNode node) {
    if (node is MethodInvocation &&
        const {'run', 'runSync', 'start'}.contains(node.methodName.name) &&
        _isProcessTarget(node.target)) {
      found.add(node.toSource());
    }
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(unit);
  return found;
}

/// True when [source] contains a `Process.run`/`Process.start` whose argv
/// references `bin/zfa.dart` and whose executable is `dart`.
///
/// The executable is the **first** argument, tested as a whole token — never a
/// substring of the joined argv, which both missed `io.Process` (prefixed
/// target) and flagged `Process.runSync('git', ['log', '--grep=dart', …])`.
bool _spawnsJitZfa(String source) {
  final unit = parseString(content: source).unit;
  var found = false;
  void walk(AstNode node) {
    if (node is MethodInvocation &&
        (node.methodName.name == 'run' ||
            node.methodName.name == 'runSync' ||
            node.methodName.name == 'start') &&
        _isProcessTarget(node.target) &&
        _launchesDart(node.argumentList.arguments) &&
        _referencesZfaEntry(node.argumentList.arguments)) {
      found = true;
    }
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(unit);
  return found;
}

/// Accepts both `Process.run(…)` and a prefixed `io.Process.run(…)`.
bool _isProcessTarget(AstNode? target) {
  if (target is SimpleIdentifier) return target.name == 'Process';
  if (target is PrefixedIdentifier) return target.identifier.name == 'Process';
  return false;
}

final _dartExecutable = RegExp(r'''^['"](\./)?dart['"]$''');
final _dartPathExecutable = RegExp(r'''['"][^'"]*[/\\]dart['"]$''');

/// The first argument is the executable; only that token decides what is run.
bool _launchesDart(List<AstNode> arguments) {
  final executable = arguments.isEmpty ? null : arguments.first;
  if (executable == null) return false;
  final text = executable.toString();
  return _dartExecutable.hasMatch(text) || _dartPathExecutable.hasMatch(text);
}

final _zfaEntryLiteral = RegExp(r'''['"]bin/zfa\.dart['"]''');
final _zfaEntryJoin = RegExp(
  r'''join\(\s*['"]bin['"]\s*,\s*['"]zfa\.dart['"]''',
);

bool _referencesZfaEntry(List<AstNode> arguments) {
  final argText = arguments.map((a) => a.toString()).join(' ');
  return _zfaEntryLiteral.hasMatch(argText) || _zfaEntryJoin.hasMatch(argText);
}
