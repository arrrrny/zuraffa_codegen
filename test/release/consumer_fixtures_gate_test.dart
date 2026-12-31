import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/file_matchers.dart';

/// The compiled-consumer gate is not advisory (zuraffa_codegen#700).
///
/// Golden string diffs cannot see that emitted code does not compile: four
/// consecutive generator defects (#637 -> #639 -> #643 -> #648) reached
/// zuraffa_agent before a real consumer build caught them. The gate that closes
/// that hole is `scripts/verify_consumer_fixtures.sh`; this inventory keeps it
/// honest, the same way `compiles_clean_inventory_test.dart` keeps the
/// per-emitter gates honest:
///
/// - the script keeps running the whole proof (resolve, build, analyze
///   `--fatal-infos`, test) over real consumer packages;
/// - both consumer shapes stay fixtures, and each chain keeps the slice the
///   shape exists to pin (separate intent libraries, custom VPC roots,
///   dynamic_ui, presentation tests);
/// - the gate stays wired into both CI and the release workflow, because an
///   unwired gate is a script nobody runs.
void main() {
  File file(String path) => File('${Directory.current.path}/$path');

  group('compiled-consumer gate inventory', () {
    test('the script runs the whole consumer proof', () {
      final script = file('scripts/verify_consumer_fixtures.sh');
      expect(script, isFile);
      final source = script.readAsStringSync();
      expect(source, contains('set -euo pipefail'));
      for (final required in [
        // The facade must come from this checkout, the repo's gate convention.
        'self-host emit',
        // The real chain replay, and the artifact guard against a truncated
        // chain that exits 0.
        'make --only',
        'expected.txt',
        'dart pub get',
        'dart run build_runner build',
        'dart analyze --fatal-infos',
        // The shared-host concurrency cap.
        'dart test -j 2',
      ]) {
        expect(
          source,
          contains(required),
          reason: 'the compiled-consumer gate must keep running `$required`',
        );
      }
    });

    test('every constraint the gate reads comes from this checkout', () {
      final source = file('scripts/verify_consumer_fixtures.sh')
          .readAsStringSync();
      final pubspec =
          loadYaml(file('pubspec.yaml').readAsStringSync()) as YamlMap;
      final dependencies = pubspec['dependencies'] as YamlMap?;
      final devDependencies = pubspec['dev_dependencies'] as YamlMap?;
      final environment = pubspec['environment'] as YamlMap;

      // The SDK line is the manifest's, never a regex over an alias in
      // version.dart: when `emittedSdkConstraint` became an alias of
      // `packageSdkConstraint`, the extraction silently returned an empty
      // string and the guard loop exited 2 before any fixture ran (#735).
      expect(environment['sdk'], isNotNull);
      expect(source, contains('constraint_of "\$ROOT/pubspec.yaml" sdk'));

      for (final name in [
        'zuraffa_core',
        'zorphy',
        'zorphy_annotation',
        'build_runner',
        'lints',
        'test',
      ]) {
        expect(
          dependencies?[name] ?? devDependencies?[name],
          isNotNull,
          reason: 'the gate reads `$name` from the manifest',
        );
        expect(
          source,
          contains('constraint_of "\$ROOT/pubspec.yaml" $name'),
          reason: '`$name` must come from this checkout, not a frozen copy',
        );
      }
    });

    test('both consumer shapes are fixtures of the gate', () {
      for (final name in ['ui', 'agent', 'durable_sqlite']) {
        expect(
          file('scripts/consumer_fixtures/$name/chain.yaml'),
          isFile,
          reason: 'the $name consumer shape is part of the mandatory gate',
        );
        final expected = file('scripts/consumer_fixtures/$name/expected.txt');
        expect(expected, isFile);
        expect(
          expected.readAsLinesSync().where((line) => line.trim().isNotEmpty),
          isNotEmpty,
          reason: 'the $name chain needs its artifact guard',
        );
      }
    });

    test('the durable fixture pins the durable use case and sqlite persistence', () {
      final chain = file('scripts/consumer_fixtures/durable_sqlite/chain.yaml');
      expect(
        chain,
        isFile,
        reason:
            'the durable_sqlite consumer shape is part of the mandatory gate',
      );
      final steps = _steps(chain);
      final tokens = steps.map(_token).toList();

      // The durable use case is a @ZfaDurableTask declaration in the fixture's
      // minimal lib/src, emitted by the tree-scanning dda.durable step.
      expect(
        tokens.any((token) => token == 'dda.durable'),
        isTrue,
        reason: 'durable_sqlite chain must emit the durable use case via dda.durable',
      );

      // The sqlite persistence half: a typed sqlite data source per entity.
      expect(
        tokens.any((token) => token.startsWith('sqlite:')),
        isTrue,
        reason: 'durable_sqlite chain must pin sqlite persistence via a sqlite: step',
      );

      // dda.durable scans the source tree and takes no --spec/target, so the
      // step must carry neither: its token is exactly `dda.durable` (no target)
      // and its spec is empty.
      final durableEntry = _stepEntry(steps, 'dda.durable');
      expect(
        durableEntry.containsKey('spec'),
        isFalse,
        reason: 'dda.durable takes no --spec',
      );

      // The durable input must be a generated intent: ZfaDurableUseCase's I is
      // bounded by ZorphyIntentBase, and an entity is not one.
      final hasIntentInput = steps.any((step) {
        final spec = _spec(step);
        return spec?['archetype'] == 'intent';
      });
      expect(
        hasIntentInput,
        isTrue,
        reason: 'durable_sqlite chain needs a generated intent as the durable '
            'input (the ZfaDurableUseCase I bound is ZorphyIntentBase)',
      );
    });

    test('each chain exercises the slice its consumer shape declares', () {
      for (final name in ['ui', 'agent']) {
        final steps = _steps(
          file('scripts/consumer_fixtures/$name/chain.yaml'),
        );
        final tokens = steps.map(_token).toList();
        for (final plugin in [
          'entity',
          'state',
          'controller',
          'presenter',
          'view',
          'dynamic_ui',
          'test',
        ]) {
          expect(
            tokens.any((token) => token.startsWith('$plugin:')),
            isTrue,
            reason: '$name chain no longer exercises `$plugin`',
          );
        }

        // Separate intent library + a custom VPC output root: the two axes
        // #643/#639 shipped broken.
        final vpc = steps
            .map(_spec)
            .whereType<Map<String, Object?>>()
            .where((spec) => spec['outputRoot'] != null)
            .toList();
        expect(
          vpc,
          isNotEmpty,
          reason: '$name chain must move the VPC tier to a custom outputRoot',
        );
        expect(
          _specOf(steps, 'controller:')['intentsPath'],
          isNotNull,
          reason: '$name controller must import a separate intent library',
        );

        // The UiScreenDocument screen and its generated presentation test.
        final dynamicUi = _specOf(steps, 'dynamic_ui:');
        expect(dynamicUi['root'], isA<Map<String, Object?>>());
        final test = _specOf(steps, 'test:');
        expect(test['screenPath'], endsWith('_screen.json'));
        expect(test['registryPath'], endsWith('_ui_codec_registry.dart'));
      }

      // The ui shape pins the per-intent use-case path axis; the agent shape
      // pins a custom use-case root and a custom dynamic_ui directory.
      final ui = _steps(file('scripts/consumer_fixtures/ui/chain.yaml'));
      expect(
        '${_specOf(ui, 'controller:')['intents']}',
        contains('usecasePath'),
      );
      final agent = _steps(file('scripts/consumer_fixtures/agent/chain.yaml'));
      expect(_specOf(agent, 'controller:')['usecaseRoot'], isNotNull);
      final dynamicUi = _specOf(agent, 'dynamic_ui:');
      expect(dynamicUi['directory'], isNotNull);
      expect(dynamicUi['screenId'], isNotNull);
    });

    test('the constraint reader is YAML-based and typo-free', () {
      final source = file('scripts/verify_consumer_fixtures.sh')
          .readAsStringSync();
      // The ZURAUFA_CORE typo is fixed (ZURAFFA_CORE) and the fragile sed
      // extraction replaced by a python3 YAML parse of the manifest.
      expect(
        source,
        isNot(contains('ZURAUFA_CORE')),
        reason: 'the ZURAUFA_CORE typo must be fixed',
      );
      expect(
        source,
        contains('ZURAFFA_CORE'),
        reason: 'the core constraint is read as ZURAFFA_CORE',
      );
      expect(
        source,
        contains('python3'),
        reason: 'constraints come from a YAML parse, not a frozen copy',
      );
      expect(
        source,
        isNot(contains('sed -n -E')),
        reason:
            'no fragile sed constraint extraction (sed -n -E over an '
            'indented line also matched comments and the wrong section)',
      );
    });

    test('the gate is merge- and release-blocking', () {
      for (final workflow in ['ci.yaml', 'release.yml']) {
        final runs = _runSteps(file('.github/workflows/$workflow'))
            .where((run) => run.contains('verify_consumer_fixtures.sh'));
        expect(
          runs,
          isNotEmpty,
          reason:
              '$workflow must run scripts/verify_consumer_fixtures.sh: an '
              'unwired gate blocks neither a merge nor a release',
        );
      }
    });
  });
}

/// Every step of a chain file, as its raw YAML entry.
List<Object?> _steps(File chain) {
  final doc = loadYaml(chain.readAsStringSync());
  expect(doc, isA<YamlMap>());
  final steps = (doc as YamlMap)['steps'];
  expect(steps, isA<YamlList>());
  return (steps as YamlList).toList();
}

/// The `plugin:Target` token of one chain step.
String _token(Object? entry) {
  if (entry is String) return entry;
  final map = entry as YamlMap;
  return '${map['step']}';
}

/// The spec map of one chain step, or null when it carries none.
Map<String, Object?>? _spec(Object? entry) {
  if (entry is! YamlMap) return null;
  final spec = entry['spec'];
  if (spec is! YamlMap) return null;
  return _plain(spec) as Map<String, Object?>;
}

/// YAML nodes as plain Dart collections, so nested specs compare by shape.
Object? _plain(Object? value) {
  if (value is YamlMap) {
    return <String, Object?>{
      for (final entry in value.entries) '${entry.key}': _plain(entry.value),
    };
  }
  if (value is YamlList) {
    return <Object?>[for (final item in value) _plain(item)];
  }
  return value;
}

/// The spec of the first step whose token starts with [prefix].
Map<String, Object?> _specOf(List<Object?> steps, String prefix) {
  for (final step in steps) {
    if (_token(step).startsWith(prefix)) {
      return _spec(step) ?? const {};
    }
  }
  fail('no step starting with `$prefix`');
}

/// The raw step entry whose token is exactly [token], or fails.
Map<String, Object?> _stepEntry(List<Object?> steps, String token) {
  for (final step in steps) {
    if (_token(step) == token) {
      return Map<String, Object?>.from(step as Map);
    }
  }
  fail('no step named `$token`');
}

/// Every `run:` command in a workflow file.
List<String> _runSteps(File workflow) {
  final doc = loadYaml(workflow.readAsStringSync());
  expect(doc, isA<YamlMap>());
  final jobs = (doc as YamlMap)['jobs'];
  expect(jobs, isA<YamlMap>());
  final runs = <String>[];
  void walk(Object? node) {
    if (node is YamlMap) {
      for (final entry in node.entries) {
        if ('${entry.key}' == 'run' && entry.value is String) {
          runs.add(entry.value as String);
        } else {
          walk(entry.value);
        }
      }
    } else if (node is YamlList) {
      for (final item in node) {
        walk(item);
      }
    }
  }

  walk(jobs);
  return runs;
}
