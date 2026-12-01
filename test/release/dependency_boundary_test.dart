import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

/// Layer 2 dependency-boundary gate (ZCG-002 / arrrrny/zuraffa#2259).
///
/// The hand-written generator is Layer 2: it may depend on the kernel
/// (`zuraffa_core`) and on tool-time packages, but it must NEVER reach into the
/// generated runtime. These packages would invert the dependency direction the
/// epic forbids (Layer 3 depends on Layer 2, never the reverse):
///
///   - `flutter` / `flutter_test`  — the Layer 3 UI runtime
///   - `get_it`                    — the runtime service locator
///   - `hive_ce`                   — the runtime persistence layer
///
/// `zuraffa_core` MUST be present: it is the generator's input contract.
void main() {
  const forbidden = <String>['flutter', 'flutter_test', 'get_it', 'hive_ce'];

  test('pubspec declares zuraffa_core as the Layer 2 input contract', () {
    final doc = _pubspec(File('pubspec.yaml'));
    final prod = _keys(doc, 'dependencies');
    expect(
      prod,
      contains('zuraffa_core'),
      reason:
          'zuraffa_core is the generator input contract and must be a '
          'declared runtime dependency (arrrrny/zuraffa#2259).',
    );
  });

  test('pubspec declares none of the forbidden runtime packages', () {
    final doc = _pubspec(File('pubspec.yaml'));
    final declared = _keys(doc, 'dependencies')
      ..addAll(_keys(doc, 'dev_dependencies'));
    final offenders = declared.where(forbidden.contains).toList();
    expect(
      offenders,
      isEmpty,
      reason: 'forbidden Layer 2 dependencies: ${offenders.join(', ')}',
    );
  });

  test('no lib/ or bin/ source imports a forbidden package', () {
    final offenders = <String>[];
    for (final dir in ['lib', 'bin']) {
      final root = Directory(dir);
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        for (final pkg in forbidden) {
          if (_importsPackage(source, pkg)) {
            offenders.add('${entity.path} -> package:$pkg/');
          }
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'these sources reach into a forbidden runtime package:\n'
          '${offenders.join('\n')}',
    );
  });

  test('detector rejects forbidden and allows kernel/tool directives', () {
    const bad = <String>[
      "import 'package:flutter/material.dart';",
      'import "package:flutter_test/flutter_test.dart";',
      "import 'package:get_it/get_it.dart';",
      "export 'package:hive_ce/hive.dart';",
      "import 'dart:io' if (c) 'package:hive_ce/x.dart';",
    ];
    for (final directive in bad) {
      expect(
        _importsAny(directive, forbidden),
        isTrue,
        reason: 'detector must reject: $directive',
      );
    }

    const ok = <String>[
      "import 'dart:io';",
      "import 'package:zuraffa_core/zuraffa_core.dart';",
      "import 'package:zorphy/zorphy.dart';",
      "import 'package:analyzer/dart/ast/ast.dart';",
      "export 'src/version.dart';",
    ];
    for (final directive in ok) {
      expect(
        _importsAny(directive, forbidden),
        isFalse,
        reason: 'detector must allow: $directive',
      );
    }
  });
}

YamlMap _pubspec(File file) => loadYaml(file.readAsStringSync()) as YamlMap;

Set<String> _keys(YamlMap doc, String section) {
  final value = doc[section];
  return value is YamlMap ? value.keys.cast<String>().toSet() : <String>{};
}

bool _importsPackage(String source, String pkg) =>
    RegExp(r'''(?:import|export)\s+[^;]*['"]package:''' + pkg).hasMatch(source);

bool _importsAny(String source, Iterable<String> packages) =>
    packages.any((pkg) => _importsPackage(source, pkg));
