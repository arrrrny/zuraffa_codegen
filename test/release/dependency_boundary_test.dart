// zci-manifest-check: ignore-file — dependency-boundary test — names the banned import it asserts is absent
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/package_versions.dart';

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
///
/// The source scan is an **AST directive walk**, never a regex over file text
/// (AGENTS.md rule 1): only real `import`/`export` URIs are read, so prose in a
/// doc comment cannot trip it, and `deferred as` / conditional / concatenated
/// URIs are resolved the way the analyzer resolves them.
// zuraffa_codegen 8.0.0-dev.76 holds zuraffa_core at ^8.0.0-dev.72: zuraffa_core
// 8.0.0-dev.76 is the first release on the zorphy 5.x line and cannot resolve
// alongside zuraffa_codegen 76's enforced zorphy 3.11.8 emitter line (the zorphy
// test below and AGENTS.md pin that line). The hold is explicit — recorded in
// pubspec.yaml — the committed lock must match it, and a stale or undocumented
// hold fails (mirrors the facade _heldFacadeVersions pattern). #2322 generalized
// this gate to zuraffa_core == zuraffa_codegen's version, which broke at the
// zorphy 5.x break; the 3.x hold is restored for the 3.x line.
const _heldZuraffaCore = '8.0.0-dev.72';
const _heldZuraffaCoreConstraint = '^8.0.0-dev.72';
// The #2654/#2659 ambiguous-Field pairing: zuraffa_core .75 is the 3.x kernel
// that re-exports `Field` (unlike .72, which hides it) and resolves alongside
// the package's enforced zorphy 3.11.8 emitter, paired with codegen .76.
const _pairedZuraffaCore = '8.0.0-dev.75';
const _pairedZuraffaCoreConstraint = '^8.0.0-dev.75';

void main() {
  const forbidden = <String>['flutter', 'flutter_test', 'get_it', 'hive_ce'];

  test(
    'pubspec declares hosted zuraffa_core as the Layer 2 input contract',
    () {
      final doc = _pubspec(File('pubspec.yaml'));
      final prod = doc['dependencies'];
      expect(prod is YamlMap, isTrue);
      final deps = prod as YamlMap;
      expect(
        deps.keys,
        contains('zuraffa_core'),
        reason:
            'zuraffa_core is the generator input contract and must be a '
            'declared runtime dependency (arrrrny/zuraffa#2259).',
      );
      final core = deps['zuraffa_core'];
      expect(
        core is String,
        isTrue,
        reason:
            'zuraffa_core must resolve from pub.dev (a string constraint), '
            'never git or path — bootstrap-only sources are retired',
      );
      final holds3x = core == _heldZuraffaCoreConstraint;
      final paired = core == _pairedZuraffaCoreConstraint;
      final tracksKernel = core == '^$packageVersion';
      expect(
        holds3x || paired || tracksKernel,
        isTrue,
        reason:
            'zuraffa_core must track zuraffa_codegen ($packageVersion), hold '
            '^$_heldZuraffaCore (the 3.x-compatible kernel; zuraffa_core 76 is '
            'the zorphy 5.x break), or pair ^$_pairedZuraffaCoreConstraint for '
            'the #2654/#2659 ambiguous-Field pairing. A hold/pair must be '
            'documented in pubspec.yaml.',
      );
      if (holds3x || paired) {
        final documented =
            holds3x ? 'zuraffa_core hold' : _pairedZuraffaCoreConstraint;
        expect(
          File('pubspec.yaml').readAsStringSync(),
          contains(documented),
          reason: 'the zuraffa_core hold/pairing must be documented in pubspec.yaml',
        );
      }
    },
  );

  test('committed lock resolves zuraffa_core from hosted pub.dev', () {
    final lock = loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap;
    final packages = lock['packages'] as YamlMap;
    final core = packages['zuraffa_core'] as YamlMap;
    expect(core['source'], 'hosted');
    expect(
      core['description'] is YamlMap,
      isTrue,
      reason: 'hosted lock entries use a description map',
    );
    final description = core['description'] as YamlMap;
    expect(description['name'], 'zuraffa_core');
    expect(description['url'], 'https://pub.dev');
    final constraint =
        _pubspec(File('pubspec.yaml'))['dependencies']['zuraffa_core']
            as String;
    final expectedLock = constraint == _heldZuraffaCoreConstraint
        ? _heldZuraffaCore
        : constraint == _pairedZuraffaCoreConstraint
            ? _pairedZuraffaCore
            : packageVersion;
    expect(
      core['version'],
      expectedLock,
      reason:
          'lock must match the zuraffa_core constraint ($constraint) and pin the '
          'currently released compatible kernel; a stale or ghost lock fails',
    );
  });

  test(
    'pubspec declares the zorphy floors and the lock pins hosted versions',
    () {
      // Two facts, named separately: the *declared* floors below, and the
      // *locked* versions. The lock follows the generator's own zorphy line:
      // 3.11.8, the newest 3.x stable this release emits against. The lock
      // also stays resolvable by the facade runtime half: the current release
      // declares `zorphy_annotation ^3.11.4`, which 3.11.8 satisfies — the
      // facade moved onto the current line once its release published
      // (facade_lock_line_test holds no exception any more).
      const constraint = {'zorphy': '3.11.8', 'zorphy_annotation': '3.11.8'};
      const locked = {'zorphy': '3.11.8', 'zorphy_annotation': '3.11.8'};
      final doc = _pubspec(File('pubspec.yaml'));
      final deps = doc['dependencies'] as YamlMap;
      for (final entry in constraint.entries) {
        expect(
          deps[entry.key],
          '^${entry.value}',
          reason:
              '${entry.key} must declare the hosted ^${entry.value} stable '
              'release (the 3.0.0-dev.N prerelease line is retired)',
        );
      }
      expect(
        doc.containsKey('dependency_overrides'),
        isFalse,
        reason:
            'a published package must resolve zorphy from pub.dev, never a '
            'git override',
      );

      final lock = loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap;
      final packages = lock['packages'] as YamlMap;
      for (final entry in locked.entries) {
        final lockedPkg = packages[entry.key] as YamlMap;
        expect(lockedPkg['source'], 'hosted', reason: '${entry.key} source');
        expect(
          lockedPkg['version'],
          entry.value,
          reason: 'lock must pin ${entry.key} ${entry.value} hosted',
        );
        final description = lockedPkg['description'] as YamlMap;
        expect(description['url'], 'https://pub.dev', reason: entry.key);
      }
    },
  );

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
      "import 'package:hive_ce/x.dart' deferred as h;",
      "import 'dart:io' if (c) 'package:hive_ce/x.dart';",
      "import 'package:get_it/get_it.dart' as gi;",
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

    // Prose is not a directive: a doc comment naming a forbidden import must
    // not trip the gate (the raw-regex false positive this replaced).
    const prose = '''
/// Never write `import 'package:flutter/material.dart';` in a generator.
library;

void f() {}
''';
    expect(
      _importsAny(prose, forbidden),
      isFalse,
      reason: 'detector must ignore a forbidden import named in a comment',
    );
  });
}

YamlMap _pubspec(File file) => loadYaml(file.readAsStringSync()) as YamlMap;

Set<String> _keys(YamlMap doc, String section) {
  final value = doc[section];
  return value is YamlMap ? value.keys.cast<String>().toSet() : <String>{};
}

/// The set of `package:<pkg>/…` URIs reachable from [source] through real
/// `import`/`export` directives — conditional (`if (c) …`) URIs included, which
/// the analyzer models as `Configuration` nodes on the directive, not as its own
/// `uri`.
Set<String> _importedPackages(String source) {
  final unit = parseString(content: source).unit;
  final uris = <String>{};
  for (final directive in unit.directives) {
    final own = _directiveUri(directive);
    if (own != null) uris.add(own);
    if (directive case NamespaceDirective(:final configurations)) {
      uris.addAll(_conditionalUris(configurations));
    }
  }
  return uris.where((uri) => uri.startsWith('package:')).toSet();
}

/// The directive's own URI, or `null` for a directive that has none.
String? _directiveUri(Directive directive) =>
    directive is UriBasedDirective ? directive.uri.stringValue : null;

/// The `if (c) …` URIs of a directive, one per `Configuration`.
Iterable<String> _conditionalUris(
  NodeList<Configuration> configurations,
) sync* {
  for (final configuration in configurations) {
    yield configuration.uri.stringValue!;
  }
}

bool _importsPackage(String source, String pkg) =>
    _importedPackages(source)
        .any((uri) => uri == 'package:$pkg' || uri.startsWith('package:$pkg/'));

bool _importsAny(String source, Iterable<String> packages) =>
    packages.any((pkg) => _importsPackage(source, pkg));
