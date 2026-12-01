import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

/// 100% `package:code_builder` conformance (ZCG-002 / arrrrny/zuraffa#2259).
///
/// The zorphy constitution forbids hand-rolled string emission: every generator
/// builds output through `code_builder` idioms, never by instantiating a
/// `StringBuffer` and concatenating. This gate walks the AST of every
/// `lib/**.dart` and `bin/**.dart` file and fails the moment a `StringBuffer`
/// is instantiated.
///
/// **Scope.** The rule is "zero `StringBuffer` in emission paths", so the scan
/// covers all of `lib/` and `bin/` and matches on *behaviour*, not on a class
/// name suffix — a `FooGenerator` is not the only shape an emitter can take.
///
/// **The one documented exemption** is `lib/tdd_verify.dart`: it is the
/// hand-written developer tool that shells out to `dart test`/`dart analyze`
/// and tokenizes a command line. It emits no Zuraffa code — it is the gate
/// runner, not a generator — so its single `StringBuffer` (argv tokenizing) is
/// out of the rule's scope by construction. Every other file under `lib/`
/// and `bin/` is held to the rule.
void main() {
  test('lib/ and bin/ exist so the code_builder gate has a scope', () {
    expect(
      Directory('lib').existsSync(),
      isTrue,
      reason: 'lib must exist — the generator source lives there',
    );
  });

  test('no source under lib/ or bin/ instantiates StringBuffer', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (_isExempt(entity.path)) continue;
        offenders.addAll(_stringBufferOffenders(entity));
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these sources build output with StringBuffer instead of '
          'package:code_builder:\n${offenders.join('\n')}',
    );
  });

  test('detector flags StringBuffer anywhere and allows code_builder', () {
    const inGenerator = '''
class FooGenerator {
  String emit() {
    final sb = StringBuffer();
    sb.writeln('class A {}');
    return sb.toString();
  }
}
''';
    expect(
      _offendersInSource(inGenerator),
      isTrue,
      reason: 'detector must flag StringBuffer inside a *Generator class',
    );

    const viaCodeBuilder = '''
class FooGenerator {
  String emit() {
    final spec = Class((b) => b..name = 'A');
    return spec.accept(DartEmitter()).toString();
  }
}
''';
    expect(
      _offendersInSource(viaCodeBuilder),
      isFalse,
      reason: 'detector must allow code_builder emission',
    );

    const nonRoleClass = '''
class ZfaWriter {
  String emit() {
    final sb = StringBuffer();
    return sb.toString();
  }
}
''';
    expect(
      _offendersInSource(nonRoleClass),
      isTrue,
      reason:
          'detector must flag StringBuffer in a class without a role suffix',
    );

    const topLevelFunction = '''
String emitFoo() {
  final sb = StringBuffer();
  return sb.toString();
}
''';
    expect(
      _offendersInSource(topLevelFunction),
      isTrue,
      reason: 'detector must flag StringBuffer in a top-level function',
    );

    const plain = '''
class Plain {
  String join(Iterable<String> parts) {
    final sb = StringBuffer();
    for (final p in parts) {
      sb.write(p);
    }
    return sb.toString();
  }
}
''';
    expect(
      _offendersInSource(plain),
      isTrue,
      reason: 'the rule is zero StringBuffer in lib/ and bin/, not per role',
    );
  });
}

/// Paths exempt from the rule, documented above: the gate runner itself.
const _exemptPaths = <String>{'lib/tdd_verify.dart'};

bool _isExempt(String path) =>
    _exemptPaths.contains(path.replaceAll('\\', '/'));

List<String> _stringBufferOffenders(File file) {
  final offenders = <String>[];
  final unit = parseString(content: file.readAsStringSync()).unit;
  if (_unitInstantiatesStringBuffer(unit)) offenders.add(file.path);
  return offenders;
}

bool _offendersInSource(String source) {
  final unit = parseString(content: source).unit;
  return _unitInstantiatesStringBuffer(unit);
}

bool _unitInstantiatesStringBuffer(CompilationUnit unit) {
  var found = false;
  void walk(AstNode node) {
    if (node is InstanceCreationExpression &&
        node.constructorName.type.name.lexeme == 'StringBuffer') {
      found = true;
    }
    // analyzer 14.x parses a bare `StringBuffer()` (no `new`) as a method
    // invocation, so the gate must catch that form too.
    if (node is MethodInvocation && node.methodName.name == 'StringBuffer') {
      found = true;
    }
    for (final child in node.childEntities.whereType<AstNode>()) {
      walk(child);
    }
  }

  walk(unit);
  return found;
}
