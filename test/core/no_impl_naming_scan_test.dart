import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

/// Role-descriptive naming gate (ZCG-002 / arrrrny/zuraffa#2196).
///
/// A class or file whose name ends in `Impl` names an implementation detail, not
/// a role. The generator names every type after the role it plays
/// (`FooGenerator`, `FooEmitter`, `BarFactory`), so an `*Impl` suffix is a
/// conformance failure wherever it appears under `lib/` or `bin/`.
void main() {
  test('no class under lib/ or bin/ is named with an Impl suffix', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final unit = parseString(content: entity.readAsStringSync()).unit;
        for (final decl in unit.childEntities.whereType<ClassDeclaration>()) {
          final name = decl.namePart.typeName.lexeme;
          if (_isImplName(name)) {
            offenders.add('${entity.path}: class $name');
          }
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these classes use an *Impl name instead of a role-descriptive one '
          '(#2196):\n${offenders.join('\n')}',
    );
  });

  test('no file under lib/ or bin/ is named with an Impl suffix', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final stem = entity.uri.pathSegments.last.replaceFirst(
          RegExp(r'\.dart$'),
          '',
        );
        if (_isImplName(stem)) offenders.add(entity.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these files use an *Impl name instead of a role-descriptive one '
          '(#2196):\n${offenders.join('\n')}',
    );
  });

  test('detector flags Impl names and allows role-descriptive names', () {
    for (final name in ['FooImpl', 'ZfaStoreImpl', 'Impl']) {
      expect(_isImplName(name), isTrue, reason: 'must reject: $name');
    }
    for (final name in ['FooGenerator', 'ZfaStore', 'Emitter', 'BarFactory']) {
      expect(_isImplName(name), isFalse, reason: 'must allow: $name');
    }
  });
}

final _implSuffix = RegExp(r'Impl$');

bool _isImplName(String name) => _implSuffix.hasMatch(name);
