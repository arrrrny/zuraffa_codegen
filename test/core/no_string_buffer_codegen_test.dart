import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

/// 100% `package:code_builder` conformance (ZCG-002 / arrrrny/zuraffa#2259).
///
/// The zorphy constitution forbids hand-rolled string emission: every generator,
/// emitter, factory or pattern class must build output through `code_builder`
/// idioms, never by instantiating a `StringBuffer` and concatenating. This gate
/// walks the AST of every `lib/src/**.dart` file and fails the moment a
/// `StringBuffer` is instantiated inside such a class.
void main() {
  test('lib/src exists so the code_builder gate has a scope', () {
    expect(
      Directory('lib/src').existsSync(),
      isTrue,
      reason: 'lib/src must exist — the generator source lives there',
    );
  });

  test(
    'no generator/emitter/factory/pattern class instantiates StringBuffer',
    () {
      final offenders = <String>[];
      final srcDir = Directory('lib/src');
      if (srcDir.existsSync()) {
        for (final entity in srcDir.listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) continue;
          offenders.addAll(_stringBufferOffenders(entity));
        }
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'these generator classes build output with StringBuffer instead of '
            'package:code_builder:\n${offenders.join('\n')}',
      );
    },
  );

  test(
    'detector flags StringBuffer in a generator class and allows code_builder',
    () {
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
        _offendersInSource('FooGenerator', inGenerator),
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
        _offendersInSource('FooGenerator', viaCodeBuilder),
        isFalse,
        reason: 'detector must allow code_builder emission',
      );

      const outsideGenerator = '''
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
        _offendersInSource('Plain', outsideGenerator),
        isFalse,
        reason: 'detector must ignore non-generator classes',
      );
    },
  );
}

/// Names that mark a class as a code-emitting role (generator/emitter/factory/
/// pattern). Matched case-insensitively as a name suffix.
final _codegenRole = RegExp(
  r'(generator|emitter|factory|pattern)$',
  caseSensitive: false,
);

List<String> _stringBufferOffenders(File file) {
  final offenders = <String>[];
  final unit = parseString(content: file.readAsStringSync()).unit;
  for (final decl in unit.childEntities.whereType<ClassDeclaration>()) {
    final name = decl.namePart.typeName.lexeme;
    if (!_codegenRole.hasMatch(name)) continue;
    if (_offendersInClass(decl)) offenders.add('${file.path}: $name');
  }
  return offenders;
}

bool _offendersInSource(String className, String source) {
  final unit = parseString(content: source).unit;
  for (final decl in unit.childEntities.whereType<ClassDeclaration>()) {
    if (decl.namePart.typeName.lexeme == className) {
      return _codegenRole.hasMatch(className) && _offendersInClass(decl);
    }
  }
  return false;
}

bool _offendersInClass(ClassDeclaration decl) {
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

  walk(decl);
  return found;
}
