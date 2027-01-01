// zci-manifest-check: ignore-file — dependency-boundary test — names the banned import it asserts is absent
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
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
///
/// The source scan is an **AST directive walk**, never a regex over file text
/// (AGENTS.md rule 1): only real `import`/`export` URIs are read, so prose in a
/// doc comment cannot trip it, and `deferred as` / conditional / concatenated
/// URIs are resolved the way the analyzer resolves them.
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
      // zuraffa_core tracks the zorphy 3.11.9 line — .72 (the hold) or .75
      // (the #2654/#2659 ambiguous-Field pairing, which re-exports `Field`) —
      // see the committed lock and pubspec.yaml — not the package version .76:
      // zuraffa_core 8.0.0-dev.76 requires zorphy_annotation ^5.0.0, a line
      // this generator does not target. Assert the real 3.x pin: .72 or .75.
      expect(
        core == '^8.0.0-dev.72' || core == '^8.0.0-dev.75',
        isTrue,
        reason:
            'zuraffa_core must be pinned to a hosted 3.x kernel: the .72 hold '
            'or the .75 #2659 pairing (not the .76 zorphy-5.x line)',
      );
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
    expect(
      core['version'] == '8.0.0-dev.72' || core['version'] == '8.0.0-dev.75',
      isTrue,
      reason:
          'lock must pin the zuraffa_core 3.x kernel (.72 hold or .75 #2659 '
          'pairing) from hosted pub.dev; a stale or ghost lock fails',
    );
  });

  test(
    'pubspec declares the zorphy floors and the lock pins hosted versions',
    () {
      // Two facts, named separately: the *declared* floors below, and the
      // *locked* versions. The lock follows the generator's own zorphy line:
      // 5.0.0, the descriptor-field rename the emitted parts are generated
      // against (#2682). The dev-time `dependency_overrides` shim forcing
      // zorphy_annotation ^5.0.0 stays hosted-only — a published package's
      // overrides are invisible to its consumers, so publishability holds
      // exactly as long as no override names a git or path source.
      const constraint = {'zorphy': '5.0.0', 'zorphy_annotation': '5.0.0'};
      const locked = {'zorphy': '5.0.0', 'zorphy_annotation': '5.0.0'};
      final doc = _pubspec(File('pubspec.yaml'));
      final deps = doc['dependencies'] as YamlMap;
      for (final entry in constraint.entries) {
        expect(
          deps[entry.key],
          '^${entry.value}',
          reason:
              '${entry.key} must declare the hosted ^${entry.value} stable '
              'release (issue #2682: the descriptor-field rename the '
              'generated parts are built against)',
        );
      }
      final overrides = doc['dependency_overrides'];
      if (overrides is YamlMap) {
        for (final entry in overrides.entries) {
          final spec = entry.value;
          final nonHosted =
              spec is YamlMap &&
              (spec.containsKey('git') || spec.containsKey('path'));
          expect(
            nonHosted,
            isFalse,
            reason:
                '${entry.key} override must be hosted — a published package '
                'resolves dependencies from pub.dev, never a git/path '
                'source (the #2682 zorphy_annotation ^5.0.0 dev-time shim '
                'is hosted and its removal trigger is documented in '
                'pubspec.yaml)',
          );
        }
      }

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
