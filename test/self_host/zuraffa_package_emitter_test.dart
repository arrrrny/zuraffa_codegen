// zci-manifest-check: ignore-file — self-host emitter test/fixture — names the proof.v2 header / banned symbols it asserts
import 'dart:io';

import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/file_matchers.dart';

/// The `package:zuraffa` Layer 3 emitter (ZCG-011 / issue #45).
///
/// The emitter is the composition root of the real Layer 3 axis factories
/// (capability, persistence, link, DI/bootstrap, testing, route-runtime, sync):
/// a pubspec whose
/// dependency set is exactly what the emitted files import (plus the `test`
/// dev-dependency), a curated barrel that re-exports the core surface and every
/// emitted module, one real implementation per axis file, and a smoke test so
/// the package passes its own `dart test`. Every Dart file carries the
/// `proof.v2` provenance header, and the whole emission is byte-deterministic
/// (issue #128).
/// The full bootstrap emission (root + facade + lifecycle parts,
/// zuraffa_codegen#1866/#2020): the facade class and the run body / storage
/// switch live in the parts, so content spanning the split is asserted on the
/// combined source.
String combinedBootstrap(Map<String, String> files) =>
    '${files['lib/src/di/zuraffa_bootstrap.dart']}\n'
    '${files['lib/src/di/zuraffa_bootstrap/facade.dart'] ?? ''}\n'
    '${files['lib/src/di/zuraffa_bootstrap/lifecycle.dart'] ?? ''}';

/// The relative module paths a barrel text exports (`export '…';` lines),
/// in file order, with the full path (e.g. `src/data/…/x.dart`); curated
/// `package:`/`dart:` re-exports are not modules and are excluded.
List<String> relativeExports(String content) =>
    <String>[
          for (final line in content.split('\n'))
            if (line.startsWith("export '") && line.endsWith("';"))
              line.substring("export '".length, line.length - 2),
        ]
        .where((uri) => !uri.startsWith('package:') && !uri.startsWith('dart:'))
        .toList();

/// Resolves a package-relative URI [uri] against [from] (a `lib/…` path),
/// failing closed when it escapes the package root.
String? resolveRelative(String from, String uri) {
  final base = from.split('/').sublist(0, from.split('/').length - 1);
  for (final part in uri.split('/')) {
    if (part == '.') continue;
    if (part == '..') {
      if (base.isEmpty) return null;
      base.removeLast();
    } else {
      base.add(part);
    }
  }
  return base.join('/');
}

/// The test-side mirror of the web-barrel purity rule: [rel] is web-safe iff
/// neither it nor any relative import/export/part it pulls in carries a
/// `dart:io`, `dart:isolate`, or `package:sqlite3/` import; a dangling target
/// fails closed. Dart resolves a URI that is neither `dart:` nor `package:`
/// relative to the referring library, so bare and `./`-prefixed refs are both
/// followed. Independent of the production filter — a filter that only tests
/// itself proves nothing (AGENTS.md rule 14).
bool isWebSafe(Map<String, String> files, String rel) {
  bool isForbidden(String uri) =>
      uri == 'dart:io' ||
      uri == 'dart:isolate' ||
      uri.startsWith('package:sqlite3/');

  final seen = <String>{};
  final stack = <String>[rel];
  while (stack.isNotEmpty) {
    final current = stack.removeLast();
    if (!seen.add(current)) continue;
    final file = files['lib/$current'];
    if (file == null) return false; // dangling: fail closed
    for (final m in RegExp(
      r"(?:import|export|part)\s+'([^']*)'",
    ).allMatches(file)) {
      final uri = m.group(1)!;
      if (uri.startsWith('dart:') || uri.startsWith('package:')) {
        if (isForbidden(uri)) return false;
      } else {
        final target = resolveRelative('lib/$current', uri);
        if (target == null) return false; // leaves the package: fail closed
        stack.add(target.substring('lib/'.length));
      }
    }
  }
  return true;
}

void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.1',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [
      CapabilityDescriptor(name: 'clock'),
      CapabilityDescriptor(name: 'crypto_hash'),
      CapabilityDescriptor(name: 'i18n'),
      CapabilityDescriptor(name: 'random_id'),
      CapabilityDescriptor(name: 'session'),
    ],
    bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
  );

  Map<String, String> emitMap(Manifest m) => {
    for (final op in ZuraffaPackageEmitter().emit(m)) op.path: op.content!,
  };

  /// The formatter both format-clean assertions use.
  ///
  /// One configuration, at the language version the emitted pubspec pins
  /// ([emittedSdkConstraint]) rather than dart_style's ceiling: a version
  /// change then moves one place, and the assertions stay on the language the
  /// facade's `dart format` gate parses (issue #1353).
  DartFormatter emittedFormatter() =>
      DartFormatter(languageVersion: sdkLanguageVersion(emittedSdkConstraint));

  group('ZuraffaPackageEmitter', () {
    test('emits a sorted file set composing every axis factory', () {
      final ops = ZuraffaPackageEmitter().emit(manifest);
      final paths = ops.map((o) => o.path).toList();

      expect(paths, isNotEmpty);
      expect(
        paths,
        orderedEquals(List<String>.from(paths)..sort()),
        reason: 'file operations must be emitted in sorted path order',
      );
      expect(paths, contains('pubspec.yaml'));
      expect(paths, contains('lib/zuraffa.dart'));
      expect(paths, contains('test/smoke_test.dart'));
      // One real file from each axis factory (issue #128).
      expect(
        paths,
        contains('lib/src/data/providers/system_clock_provider.dart'),
      );
      expect(
        paths,
        contains('lib/src/persistence/in_memory_store_datasource.dart'),
      );
      expect(paths, contains('lib/src/link/in_process_zfa_link.dart'));
      expect(paths, contains('lib/src/di/zfa_container.dart'));
      expect(paths, contains('lib/zuraffa_testing.dart'));
    });

    test('the pubspec dependency set is exactly what the files import', () {
      final files = emitMap(manifest);
      final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final deps = doc['dependencies'] as YamlMap;

      // crypto (SHA-256 provider) + uuid (random-id provider) + http (the sync
      // axis's HTTP-JSON transport, #379) + sqlite3 (the durable storage
      // backend's native driver, #419) + the curated annotation + core.
      // get_it / hive_ce are NOT declared: no emitted file imports them
      // (issue #128 dependency gate).
      expect(deps.keys.toList()..sort(), <String>[
        'crypto',
        'http',
        'sqlite3',
        'uuid',
        'zorphy_annotation',
        'zuraffa_core',
      ], reason: 'the emitted pubspec must declare exactly the imported set');
      expect(
        deps['zuraffa_core'],
        '>=8.0.0-dev.1 <9.0.0',
        reason:
            'a compatible range, not a bare exact pin: ecosystem libraries '
            'depend on ^8.0.0-dev.N, and an exact pin makes the two '
            'constraints unsatisfiable in one solve (#553)',
      );
      // The ceiling is derived from the parsed major: the first stable kernel
      // must not emit the empty range `>=8.0.0 <8.0.0`.
      final stable = emitMap(
        Manifest(
          coreVersion: '8.0.0',
          publicSurface: manifest.publicSurface,
          capabilities: manifest.capabilities,
          bridges: manifest.bridges,
        ),
      );
      final stableDeps =
          (loadYaml(stable['pubspec.yaml']!) as YamlMap)['dependencies']
              as YamlMap;
      expect(stableDeps['zuraffa_core'], '>=8.0.0 <9.0.0');
      expect(
        deps['zorphy_annotation'],
        packageZorphyAnnotationConstraint,
        reason:
            'the facade re-exports the archetype annotations, so it can never '
            'declare an annotation line below the one this generator emits '
            'against (issue #770)',
      );
      expect(
        (doc['dev_dependencies'] as YamlMap).keys,
        containsAll(<String>['lints', 'test']),
        reason:
            'test runs the emitted smoke test and lints unblocks the '
            "facade's intended analysis_options include (issue #770)",
      );

      const toolTime = [
        'analyzer',
        'code_builder',
        'dart_style',
        'vm_service',
        'args',
        'go_router',
      ];
      for (final pkg in toolTime) {
        expect(
          deps.keys,
          isNot(contains(pkg)),
          reason: 'Layer 3 must not depend on tool-time package $pkg',
        );
      }
    });

    test(
      'the facade pubspec declares zuraffa_ci: ^1.5.16 in dev_dependencies',
      () {
        final doc = loadYaml(emitMap(manifest)['pubspec.yaml']!) as YamlMap;
        final dev = doc['dev_dependencies'] as YamlMap;

        // The facade is a CI consumer of zuraffa_ci; without this line the
        // zuuraffa consumer's hand-added dependency is dropped by the next
        // self-host emit and byte-diffs as drift (issue #1880).
        expect(
          dev['zuraffa_ci'],
          '^1.5.16',
          reason:
              'the facade must declare zuraffa_ci in dev_dependencies so a '
              'consumer re-emits without drift (issue #1880)',
        );
      },
    );

    test('dev.77+ emits conditional lib/zuraffa.dart + lib/io.dart + web-safe lib/zuraffa_web.dart (#2760)', () {
      final files = emitMap(
        Manifest(
          coreVersion: '8.0.0-dev.80',
          publicSurface: manifest.publicSurface,
          capabilities: manifest.capabilities,
          bridges: manifest.bridges,
        ),
      );
      expect(files, contains('lib/io.dart'));
      expect(files, contains('lib/zuraffa_web.dart'));
      expect(
        files['lib/zuraffa.dart'],
        contains(
          "export 'io.dart' if (dart.library.js_interop) 'zuraffa_web.dart';",
        ),
      );
      expect(files['lib/io.dart'], contains('package:zuraffa_core/io.dart'));
      expect(files['lib/zuraffa_web.dart'], isNot(contains('dart:ffi')));
      expect(files['lib/zuraffa_web.dart'], isNot(contains('dart:io')));
      expect(files['lib/zuraffa_web.dart'], isNot(contains('sqlite3')));
      expect(
        files['lib/zuraffa_web.dart'],
        isNot(contains('package:zuraffa_core/io.dart')),
      );
    });

    test('the pubspec declares the canonical repository url', () {
      final doc = loadYaml(emitMap(manifest)['pubspec.yaml']!) as YamlMap;

      // `dart pub publish --dry-run` exits 65 when neither `homepage` nor
      // `repository` is declared, so the emitter owns this line
      // (issue #267 / zuraffa#2332).
      expect(doc['repository'], 'https://github.com/arrrrny/zuraffa');
    });

    test('the zorphy_annotation pin is floored at this package line', () {
      String pinFor(String constraint) {
        final files = emitMap(
          Manifest(
            coreVersion: manifest.coreVersion,
            publicSurface: manifest.publicSurface,
            capabilities: manifest.capabilities,
            bridges: manifest.bridges,
            zorphyAnnotationConstraint: constraint,
          ),
        );
        final doc = loadYaml(files['pubspec.yaml']!) as YamlMap;
        return (doc['dependencies'] as YamlMap)['zorphy_annotation'] as String;
      }

      // The kernel's pin may trail this generator's line for a release window
      // (the bump is tracked in arrrrny/zuraffa_core#342): the facade must
      // still declare the line it was emitted against.
      expect(pinFor('^3.9.0'), packageZorphyAnnotationConstraint);
      expect(pinFor('^3.8.0'), packageZorphyAnnotationConstraint);
      // A kernel pin that only partially overlaps the floor emits the
      // intersection: never below the floor, never contradicting the kernel.
      expect(pinFor('>=3.11.7 <3.11.10'), '>=3.11.9 <3.11.10');
      // A kernel pin the floor cannot satisfy, or one stricter than it, is
      // kept verbatim: the facade never contradicts its own kernel.
      expect(pinFor('^4.0.0'), '^4.0.0');
      expect(pinFor('^3.9.4'), packageZorphyAnnotationConstraint);
      expect(pinFor('^2.0.0'), '^2.0.0');
      // A kernel pin below the floor is lifted to it: the facade must never
      // resolve an annotation below the one that emitted it (issue #770).
      expect(pinFor('^3.9.2'), packageZorphyAnnotationConstraint);
    });

    test('every emitted Dart file carries the proof.v2 provenance header', () {
      final files = emitMap(manifest);
      files.forEach((path, content) {
        if (!path.endsWith('.dart')) return;
        expect(
          content,
          startsWith('// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'),
          reason: '$path is missing the GENERATED header',
        );
        // Every generated Dart file carries exactly one `proof.v2`
        // provenance line pinning the core version it was derived from.
        // Module files are `package:zuraffa | layer:3`; the durable runtime
        // backends (#79, #76 row 8) are `package:host | layer:runtime` and
        // additionally name their backend.
        final provenance = content
            .split('\n')
            .where((line) => line.startsWith('// proof.v2 | '))
            .toList();
        expect(
          provenance,
          hasLength(1),
          reason: '$path must carry exactly one proof.v2 provenance line',
        );
        expect(
          RegExp(
            r'^// proof\.v2 \| '
            r'(package:zuraffa \| layer:3'
            r'|package:host \| layer:runtime \| backend:[a-z_]+)'
            r' \| source:zuraffa_core@8\.0\.0-dev\.\d+$',
          ).hasMatch(provenance.single),
          isTrue,
          reason:
              '$path has an unrecognized provenance shape: '
              '${provenance.single}',
        );
      });
    });

    test('the barrel re-exports the curated core surface and the modules', () {
      final barrel = emitMap(manifest)['lib/zuraffa.dart']!;
      final flat = barrel.replaceAll(RegExp(r'\s+'), ' ');
      expect(
        flat,
        contains(
          "export 'package:zuraffa_core/runtime.dart' hide "
          'ZfaCapabilityDescriptor, ZfaDiBootstrapDescriptor, '
          'ZfaLinkDescriptor, ZfaWidgetBridgeDescriptor;',
        ),
      );
      expect(flat, contains("export 'package:zuraffa_core/durable.dart';"));
      expect(
        flat,
        isNot(contains("export 'package:zuraffa_core/zuraffa_core.dart';")),
      );
      expect(
        flat,
        contains(
          "export 'package:zorphy_annotation/zorphy_annotation.dart' show ",
        ),
      );
      expect(
        barrel,
        contains("export 'src/data/providers/system_clock_provider.dart';"),
      );
      expect(barrel, contains("export 'src/di/zfa_container.dart';"));
    });

    test('the barrel exports emitted lib modules only', () {
      // The two filters that build the module list: `lib/`-prefixed `.dart`
      // paths, minus the two barrels. Each half is asserted on its own, so a
      // filter that admits a non-module (or drops the prefix) fails here
      // instead of surviving as an equivalent-looking mutant (AGENTS.md rule
      // 14).
      final barrel = emitMap(manifest)['lib/zuraffa.dart']!;

      for (final excluded in const [
        "export 'zuraffa.dart';",
        "export 'zuraffa_testing.dart';",
      ]) {
        expect(
          barrel,
          isNot(contains(excluded)),
          reason: 'the barrel must not export itself: $excluded',
        );
      }
      expect(barrel, isNot(contains('test/smoke_test.dart')));
      expect(barrel, isNot(contains('pubspec')));
      for (final line in barrel.split('\n')) {
        if (!line.startsWith('export ')) continue;
        expect(
          line,
          anyOf(
            contains("export 'package:"),
            matches(RegExp(r"^export 'src/[^']+\.dart';$")),
          ),
          reason:
              'a barrel export must be a package URI or an src module: $line',
        );
      }
    });

    test('emission is byte-deterministic', () {
      expect(emitMap(manifest), emitMap(manifest));
    });

    test('every emitted Dart file is dart format clean', () {
      // The facade CI gate is `dart format --set-exit-if-changed`, and the
      // verify pin is the emitter's bytes: a file the emitter writes
      // unformatted makes the two gates mutually exclusive (issue #365).
      final formatter = emittedFormatter();
      emitMap(manifest).forEach((path, content) {
        if (!path.endsWith('.dart')) return;
        expect(
          formatter.format(content),
          content,
          reason: '$path is not dart format clean',
        );
      });
    });

    test('capabilities drive `zuraffa` emission; bridges and surface do not', () {
      // The capability axis is load-bearing: a manifest that declares `clock`
      // gets clock providers, one that declares nothing gets none, and a name
      // without an emitter fails closed. `publicSurface` and `bridges` still
      // do not reach `zuraffa` (the barrel re-exports the curated
      // `ZfaLayerSpec` allowlist; `bridges` feeds the Flutter emitter), and all
      // three still pin equality.
      const onlySession = Manifest(
        coreVersion: '8.0.0-dev.13',
        publicSurface: ['Result', 'ZfaContext'],
        capabilities: [CapabilityDescriptor(name: 'session')],
        bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
      );
      const noCapabilities = Manifest(
        coreVersion: '8.0.0-dev.13',
        publicSurface: ['Result', 'ZfaContext'],
        capabilities: [],
        bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
      );
      const variantBridges = Manifest(
        coreVersion: '8.0.0-dev.13',
        publicSurface: ['Result', 'ZfaContext'],
        capabilities: [CapabilityDescriptor(name: 'session')],
        bridges: [WidgetBridgeDescriptor(widgetClass: 'ControlledWidget')],
      );
      const variantSurface = Manifest(
        coreVersion: '8.0.0-dev.13',
        publicSurface: ['ZfaContext'],
        capabilities: [CapabilityDescriptor(name: 'session')],
        bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
      );

      List<String> capabilityFiles(Manifest m) =>
          emitMap(m).keys
              // The process-owner provider is a DI dependency and the
              // system clock a sync one, not capability-list artifacts: the
              // bootstrap leases under the first (#877) and the HTTP-JSON
              // transport reads time through the second (#1179), so both are
              // excluded from the manifest-driven set and asserted separately
              // below.
              .where(
                (path) =>
                    path.contains('/data/providers/') &&
                    !path.endsWith('process_idempotency_owner_provider.dart') &&
                    !path.endsWith('system_clock_provider.dart'),
              )
              .toList()
            ..sort();

      expect(capabilityFiles(onlySession), <String>[
        'lib/src/data/providers/in_memory_session_provider.dart',
        'lib/src/data/providers/persisted_session_provider.dart',
      ], reason: 'declaring one capability emits exactly its providers');
      expect(
        capabilityFiles(noCapabilities),
        isEmpty,
        reason: 'declaring nothing emits no capability provider at all',
      );
      // ...except the process-owner provider the bootstrap imports: it is a
      // DI dependency, present in every emission (#877).
      expect(
        emitMap(noCapabilities).keys,
        contains(
          'lib/src/data/providers/process_idempotency_owner_provider.dart',
        ),
        reason: 'the bootstrap leases under it, so it is always emitted',
      );
      expect(
        emitMap(noCapabilities).keys,
        contains('lib/src/data/providers/system_clock_provider.dart'),
        reason: 'the sync transport reads time through it, so it is emitted',
      );

      // Surface and bridges stay out of `zuraffa` emission and out of the barrel.
      for (final variant in [variantBridges, variantSurface]) {
        expect(
          emitMap(variant),
          emitMap(onlySession),
          reason: 'publicSurface/bridges must not change the emitted bytes',
        );
        expect(
          variant,
          isNot(onlySession),
          reason: 'equality pins the declared set',
        );
      }
      expect(variantBridges.bridgeSymbols, <String>['ControlledWidget']);
    });

    test('a narrowed manifest emits a facade its own tests can compile', () {
      const onlySession = Manifest(
        coreVersion: '8.0.0-dev.13',
        publicSurface: ['Result', 'ZfaContext'],
        capabilities: [CapabilityDescriptor(name: 'session')],
        bridges: [],
      );
      final files = emitMap(onlySession);
      final smoke = files['test/smoke_test.dart']!;

      expect(
        smoke,
        isNot(contains('SystemClockProvider')),
        reason: 'clock is not declared, so the facade does not emit it',
      );
      expect(smoke, contains('InMemorySessionProvider'));

      final deps =
          (((loadYaml(files['pubspec.yaml']!) as YamlMap)['dependencies'])
                  as YamlMap)
              .keys
              .cast<String>();
      expect(
        deps,
        isNot(contains('crypto')),
        reason: 'no crypto_hash capability, so no provider imports crypto',
      );
      expect(
        deps,
        isNot(contains('uuid')),
        reason: 'no random_id capability, so no provider imports uuid',
      );
      expect(deps, contains('zuraffa_core'));
    });

    test('golden: the system clock provider is pinned byte-for-byte', () {
      final provider = emitMap(
        manifest,
      )['lib/src/data/providers/system_clock_provider.dart']!;
      expect(provider, r'''
// GENERATED BY zuraffa_codegen — DO NOT EDIT
// proof.v2 | package:zuraffa | layer:3 | source:zuraffa_core@8.0.0-dev.1

import 'dart:async';

import 'package:zuraffa_core/zuraffa_core.dart';

/// Layer 3 `SystemClockProvider` capability provider (ZCG-011).
final class SystemClockProvider implements ClockService {
  const SystemClockProvider();

  @override
  DateTime now() {
    return DateTime.now();
  }

  @override
  Future<void> sleep(Duration duration) {
    return Future<void>.delayed(duration);
  }
}
''');
    });
  });

  /// The axis selection `--axes` drives (issue #201): one Layer 3 axis can land
  /// on its own, because a consumer's per-axis chain moves the pin for exactly
  /// one axis at a time and the first step used to take the whole facade.
  group('ZuraffaPackageEmitter --axes selection', () {
    /// The files every selection derives (version, the two barrels, the pubspec,
    /// the smoke test).
    const shared = <String>[
      'lib/src/version.dart',
      'lib/zuraffa.dart',
      'lib/zuraffa_web.dart',
      'pubspec.yaml',
      'test/smoke_test.dart',
    ];

    Map<String, String> emitWith(Set<SelfHostAxis> axes) => {
      for (final op in ZuraffaPackageEmitter().emit(manifest, axes: axes))
        op.path: op.content!,
    };

    test('emits only the selected axis files', () {
      final capabilityOnly = emitWith({SelfHostAxis.capability});

      // The two capabilities the fixture manifest declares (`clock`,
      // `session`) expand to eight providers, and nothing else is written.
      expect(capabilityOnly.keys.toSet(), <String>{
        ...shared,
        'lib/src/data/providers/in_memory_session_provider.dart',
        'lib/src/data/providers/map_i18n_provider.dart',
        'lib/src/data/providers/persisted_session_provider.dart',
        'lib/src/data/providers/seeded_random_id_provider.dart',
        'lib/src/data/providers/sha256_crypto_hash_provider.dart',
        'lib/src/data/providers/system_clock_provider.dart',
        'lib/src/data/providers/uuid_random_id_provider.dart',
        'lib/src/data/providers/virtual_clock_provider.dart',
      });
      // The unselected axes leave no file behind — each factory is skipped, not
      // emptied.
      for (final path in capabilityOnly.keys) {
        expect(
          path,
          anyOf(startsWith('lib/src/data/providers/'), isIn(shared)),
        );
      }
    });

    test('each axis selects only its own files', () {
      Set<String> pathsOf(SelfHostAxis axis) =>
          emitWith({axis}).keys.toSet().difference(shared.toSet());

      expect(
        pathsOf(SelfHostAxis.capability),
        everyElement(startsWith('lib/src/data/providers/')),
      );
      expect(
        pathsOf(SelfHostAxis.persistence),
        everyElement(startsWith('lib/src/persistence/')),
      );
      expect(
        pathsOf(SelfHostAxis.link),
        everyElement(startsWith('lib/src/link/')),
      );
      expect(
        pathsOf(SelfHostAxis.di),
        everyElement(
          anyOf(
            startsWith('lib/src/di/'),
            startsWith('lib/src/infrastructure/durable/'),
            // The bootstrap leases under this capability's identity, so the
            // DI axis carries its provider even when the capability axis is
            // unselected (#877).
            equals(
              'lib/src/data/providers/process_idempotency_owner_provider.dart',
            ),
          ),
        ),
      );
      expect(
        pathsOf(SelfHostAxis.testing),
        everyElement(
          anyOf(
            startsWith('lib/src/testing/'),
            equals('lib/zuraffa_testing.dart'),
          ),
        ),
      );
      // Every axis is non-empty: a selection that emitted nothing would make a
      // per-axis pin move look landed while nothing changed.
      for (final axis in SelfHostAxis.ordered) {
        expect(pathsOf(axis), isNotEmpty, reason: '${axis.wireName} is empty');
      }
    });

    test('a single-axis emission is dart format clean', () {
      // A per-axis chain step moves one axis's pin and the facade gate formats
      // the whole tree it lands in, so every selection must be clean on its
      // own, not just the all-axis default (issue #365).
      final formatter = emittedFormatter();
      for (final axis in SelfHostAxis.ordered) {
        emitWith({axis}).forEach((path, content) {
          if (!path.endsWith('.dart')) return;
          expect(
            formatter.format(content),
            content,
            reason: '${axis.wireName}: $path is not dart format clean',
          );
        });
      }
    });

    test(
      'the five per-axis emissions plus the shared files are the default',
      () {
        final union = <String>{
          ...shared,
          for (final axis in SelfHostAxis.ordered) ...emitWith({axis}).keys,
        };

        expect(emitWith(SelfHostAxis.all).keys.toSet(), union);
        expect(
          emitWith(SelfHostAxis.all),
          emitMap(manifest),
          reason: 'an absent --axes stays today\'s all-axis emission',
        );
      },
    );

    test('the boot identity has ONE source: only the process-owner provider '
        'reads procfs or sysctl', () {
      final files = emitMap(manifest);
      final readers = <String>[
        for (final entry in files.entries)
          if (entry.key.startsWith('lib/') &&
              (entry.value.contains('/proc/sys/kernel/random/boot_id') ||
                  entry.value.contains('kern.bootsessionuuid')))
            entry.key,
      ];

      expect(
        readers,
        <String>[
          'lib/src/data/providers/process_idempotency_owner_provider.dart',
        ],
        reason:
            'the bootstrap must lease under the capability\'s identity, '
            'never re-derive a boot id of its own (#877)',
      );
    });

    test('golden: the full emission is its exact file set plus the shared files', () {
      // The checked-in golden pins "no `--axes` is byte-identical to the
      // pre-selection emission" against a fixed reference instead of against
      // another call to the same emitter (AGENTS.md rule 3, issue #244 review
      // nitpick): the file set, and the four files the selection derives — the
      // runtime barrel, the web barrel, the pubspec and the smoke test —
      // byte-for-byte. Regenerating it is a deliberate act: an intentional
      // change to the shared derivation updates these fixtures in the same
      // commit. The runtime barrel fixture is deliberately NOT regenerated by
      // the web-barrel change (#2138): lib/zuraffa.dart stays byte-identical.
      final files = emitMap(manifest);
      String golden(String name) => File(
        p.join('test', 'self_host', 'fixtures', 'full_emission.$name.txt'),
      ).readAsStringSync();

      expect(
        files.keys.toList(),
        orderedEquals(golden('files').split('\n')..removeLast()),
        reason: 'the default emission is a fixed, sorted file set',
      );
      expect(files['lib/zuraffa.dart'], golden('barrel'));
      expect(files['lib/zuraffa_web.dart'], golden('zuraffa_web'));
      expect(files['pubspec.yaml'], golden('pubspec'));
      expect(files['test/smoke_test.dart'], golden('smoke_test'));
      expect(
        files['lib/src/version.dart'],
        golden('version'),
        reason:
            'the version constants are emitter output: the Layer 3 publish gate '
            'reads them, and a hand-written copy inside a generated package is '
            'the drift `verify --strict` exists to catch',
      );
    });

    test('the subset barrel re-exports the selected modules only', () {
      final barrel = emitWith({SelfHostAxis.capability})['lib/zuraffa.dart']!;

      expect(
        barrel,
        contains("export 'src/data/providers/system_clock_provider.dart';"),
      );
      expect(barrel, isNot(contains("export 'src/persistence/")));
      expect(barrel, isNot(contains("export 'src/link/")));
      expect(barrel, isNot(contains("export 'src/di/")));
      expect(barrel, isNot(contains("export 'src/testing/")));
      // The kernel surface is selection-independent: every selection
      // re-exports it.
      expect(
        barrel.replaceAll(RegExp(r'\s+'), ' '),
        contains("export 'package:zuraffa_core/runtime.dart' hide "),
      );
    });

    test('the barrel re-exports every emitted durable-substrate provider', () {
      const durable = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: ['Result', 'ZfaContext'],
        capabilities: [
          CapabilityDescriptor(name: 'idempotency_owner'),
          CapabilityDescriptor(name: 'scheduler'),
          CapabilityDescriptor(name: 'key_value_store'),
        ],
        bridges: [],
      );
      final barrel = emitMap(durable)['lib/zuraffa.dart']!;
      for (final module in <String>[
        'process_idempotency_owner_provider',
        'clock_scheduler_provider',
        'in_memory_key_value_store_provider',
        'file_key_value_store_provider',
      ]) {
        expect(
          barrel,
          contains("export 'src/data/providers/$module.dart';"),
          reason: 'the barrel must export the emitted $module',
        );
      }
    });

    test('the subset pubspec declares only what its own files import', () {
      final persistence = loadYaml(
        emitWith({SelfHostAxis.persistence})['pubspec.yaml']!,
      ) as YamlMap;
      final persistenceDeps =
          (persistence['dependencies'] as YamlMap).keys.toList()..sort();

      // `crypto` and `uuid` are capability-only imports: a persistence
      // selection must not carry them (issue #201).
      expect(persistenceDeps, <String>['zorphy_annotation', 'zuraffa_core']);

      final testing = loadYaml(
        emitWith({SelfHostAxis.testing})['pubspec.yaml']!,
      ) as YamlMap;
      // `zorphy_annotation` reaches a testing-only selection through the
      // barrel's re-export, not through an import of its own.
      expect(
        (testing['dependencies'] as YamlMap).keys.toList()..sort(),
        <String>['zorphy_annotation', 'zuraffa_core'],
      );

      final capability = loadYaml(
        emitWith({SelfHostAxis.capability})['pubspec.yaml']!,
      ) as YamlMap;
      expect(
        (capability['dependencies'] as YamlMap).keys.toList()..sort(),
        <String>['crypto', 'uuid', 'zorphy_annotation', 'zuraffa_core'],
      );
    });

    test('the smoke test names an axis provider only when it was emitted', () {
      expect(
        emitWith({SelfHostAxis.capability})['test/smoke_test.dart']!,
        contains('SystemClockProvider'),
      );
      final persistenceSmoke = emitWith({
        SelfHostAxis.persistence,
      })['test/smoke_test.dart']!;

      expect(persistenceSmoke, isNot(contains('SystemClockProvider')));
      expect(persistenceSmoke, contains('ZfaContext.root()'));
    });

    test('a non-capability selection does not validate capability names', () {
      const unknownCapability = Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: ['ZfaContext'],
        capabilities: [CapabilityDescriptor(name: 'biometrics')],
        bridges: [],
      );

      // `biometrics` has no emitter, but a persistence-only selection emits no
      // capability file, so resolving the name eagerly would fail closed on a
      // capability the selection never touches.
      expect(
        () => ZuraffaPackageEmitter().emit(
          unknownCapability,
          axes: {SelfHostAxis.persistence},
        ),
        returnsNormally,
      );
      // The capability axis itself still fails closed on the same manifest.
      expect(
        () => ZuraffaPackageEmitter().emit(
          unknownCapability,
          axes: {SelfHostAxis.capability},
        ),
        throwsArgumentError,
      );
    });
  });

  group('ZuraffaPackageEmitter --persistence selection', () {
    Map<String, String> emitWith(List<PersistenceMechanism> mechanisms) => {
      for (final op in ZuraffaPackageEmitter().emit(
        manifest,
        persistenceMechanisms: mechanisms,
      ))
        op.path: op.content!,
    };
    const withoutSqlite = <PersistenceMechanism>[
      PersistenceMechanism.inMemory,
      PersistenceMechanism.fileWal,
    ];

    test('a backend outside the selection ships neither its adapter nor its '
        'durable storage', () {
      final files = emitWith(withoutSqlite);

      expect(
        files.keys,
        isNot(contains('lib/src/persistence/sqlite_store_datasource.dart')),
      );
      expect(
        files.keys,
        isNot(
          contains(
            'lib/src/infrastructure/durable/sqlite_durable_storage.dart',
          ),
        ),
      );
      final bootstrap = combinedBootstrap(files);
      expect(bootstrap, isNot(contains('SqliteDurableStorage')));
      expect(bootstrap, isNot(contains('sqliteDatabasePath')));
      // The switch stays exhaustive over the sealed kernel union: the leaf
      // is still named, it just refuses with a typed, actionable failure.
      expect(bootstrap, contains('case SqlitePersistenceDescriptor():'));
      expect(bootstrap, contains("'storage.unsupported_backend'"));
      expect(
        bootstrap,
        contains('--> fix: select the sqlite persistence backend.'),
      );
      // No sqlite3 import anywhere, so the pubspec must not declare it.
      final deps =
          (loadYaml(files['pubspec.yaml']!) as YamlMap)['dependencies']
              as YamlMap;
      expect(deps.keys, isNot(contains('sqlite3')));
      expect(deps.keys, containsAll(<String>['http', 'zuraffa_core']));
    });

    test('dropping file_wal omits the JSON-lines durable storage too', () {
      final files = emitWith(<PersistenceMechanism>[
        PersistenceMechanism.sqlite,
      ]);

      expect(
        files.keys,
        isNot(contains('lib/src/persistence/file_wal_store_datasource.dart')),
      );
      expect(
        files.keys,
        isNot(
          contains('lib/src/infrastructure/durable/jsonl_durable_storage.dart'),
        ),
      );
      final bootstrap = combinedBootstrap(files);
      expect(bootstrap, isNot(contains('JsonlDurableStorage')));
      expect(bootstrap, contains('case FileWalPersistenceDescriptor():'));
    });

    test(
      'the dev.1 zuraffa_bootstrap split keeps root and part under 600 LOC',
      () {
        // The real dev.1 zuraffa bootstrap (#1878): the root plus the part must
        // each stay under the 600-LOC ceiling — the single file was 712 LOC.
        final files = emitMap(manifest);
        final root = files['lib/src/di/zuraffa_bootstrap.dart']!;
        final part = files['lib/src/di/zuraffa_bootstrap/lifecycle.dart']!;
        expect(
          root.split('\n').length,
          lessThanOrEqualTo(600),
          reason: 'root is ${root.split('\n').length} LOC',
        );
        expect(
          part.split('\n').length,
          lessThanOrEqualTo(600),
          reason: 'part is ${part.split('\n').length} LOC',
        );
      },
    );

    test('the default selection is every backend', () {
      expect(emitWith(PersistenceMechanism.values), emitMap(manifest));
    });

    test('a narrowed selection is byte-deterministic', () {
      expect(emitWith(withoutSqlite), emitWith(withoutSqlite));
    });
  });

  /// The mixed-tree contract a `--axes` selection implies (issue #244): the
  /// barrel and the pubspec are derived from the selection ALONE, so the
  /// selection states the facade's **accumulated** content. A per-axis chain
  /// step re-emits every axis that already landed plus its own, and the tree it
  /// leaves behind resolves — every `package:` import on disk is declared in
  /// the emitted `pubspec.yaml`. A step that DROPS an axis whose files the
  /// target still carries is outside the contract, and the second test pins
  /// that limit so the documented invariant cannot silently drift back into a
  /// bug.
  group('ZuraffaPackageEmitter --axes mixed tree', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('zcg_axes_tree_'));
    tearDown(() => root.deleteSync(recursive: true));

    /// Writes the emission for [axes] under [root], exactly as
    /// `zfa self-host emit` writes it into its target.
    void emitInto(Set<SelfHostAxis> axes) {
      for (final op in ZuraffaPackageEmitter().emit(manifest, axes: axes)) {
        final file = File(p.join(root.path, op.path));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(op.content!);
      }
    }

    /// The dependency names the `pubspec.yaml` at [root] declares.
    Set<String> declaredDependencies() {
      final pubspec = loadYaml(
        File(p.join(root.path, 'pubspec.yaml')).readAsStringSync(),
      ) as YamlMap;
      return (pubspec['dependencies'] as YamlMap).keys.cast<String>().toSet();
    }

    /// The `package:` URIs the `lib/**.dart` files at [root] import or re-export,
    /// by package name.
    Set<String> onDiskImports() {
      final packages = <String>{};
      final uri = RegExp(r"""(?:import|export)\s+'package:([^/']+)/""");
      final lib = Directory(p.join(root.path, 'lib'));
      for (final entity in lib.listSync(recursive: true, followLinks: false)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        for (final match in uri.allMatches(entity.readAsStringSync())) {
          packages.add(match.group(1)!);
        }
      }
      return packages;
    }

    test(
      'a cumulative per-axis chain leaves a tree whose imports all resolve',
      () {
        final accumulated = <SelfHostAxis>{};
        for (final axis in SelfHostAxis.ordered) {
          accumulated.add(axis);
          emitInto({...accumulated});

          expect(
            onDiskImports().difference(declaredDependencies()),
            isEmpty,
            reason:
                'after the ${axis.wireName} step every package: import on disk '
                'must be declared in the emitted pubspec.yaml (issue #244)',
          );
        }
        // The loop above has to end on the full facade, or the invariant was never
        // exercised for the axes it skipped.
        expect(accumulated, SelfHostAxis.all);
        expect(
          declaredDependencies(),
          containsAll(<String>['crypto', 'uuid', 'zorphy_annotation']),
          reason: 'the full facade declares the adapters its files import',
        );
      },
    );

    test('a step that drops a landed axis is the documented limit', () {
      emitInto(SelfHostAxis.all);
      expect(declaredDependencies(), containsAll(<String>['crypto', 'uuid']));

      // `--axes persistence` over the full tree: the capability providers stay
      // on disk (verify tolerates a file of an unselected axis), while the
      // derived pubspec drops the adapters only they import. That is why the
      // selection is the accumulated set, never a subtraction.
      emitInto({SelfHostAxis.persistence});

      expect(
        File(
          p.join(
            root.path,
            'lib/src/data/providers/sha256_crypto_hash_provider.dart',
          ),
        ),
        isFile,
        reason: 'the tolerated capability file is still on disk',
      );
      expect(
        onDiskImports().difference(declaredDependencies()),
        containsAll(<String>['crypto', 'uuid']),
        reason:
            'a dropping step under-declares the tolerated files imports — the '
            'documented mixed-tree limit on SelfHostAxis (issue #244)',
      );
    });
  });

  _durableSmokeAcceptance(manifest);
}

/// The durable smoke-test acceptance (arrrrny/zuraffa_codegen#377): the
/// emitted `test/smoke_test.dart` is not only a facade probe, it boots a
/// durable task, kills it mid-phase, resumes it from the journal and asserts a
/// compensated phase's compensation ran.
void _durableSmokeAcceptance(Manifest manifest) {
  group('ZuraffaPackageEmitter durable smoke acceptance', () {
    Map<String, String> emitMap() => {
      for (final op in ZuraffaPackageEmitter().emit(manifest))
        op.path: op.content!,
    };

    test('the smoke test imports the testing barrel only on dev.34+', () {
      // kernel #294/#302 moved the proof machinery into
      // `package:zuraffa_core/testing.dart`. The smoke test drives
      // `ZfaVirtualClock`, so the import has to follow the target kernel: on
      // dev.34+ the runtime barrels no longer export it, and below there the
      // testing import would be unused — an error, not a style nit.
      final below = {
        for (final op in ZuraffaPackageEmitter().emit(
          Manifest(
            coreVersion: '8.0.0-dev.33',
            publicSurface: manifest.publicSurface,
            capabilities: manifest.capabilities,
            bridges: manifest.bridges,
          ),
        ))
          op.path: op.content!,
      }['test/smoke_test.dart']!;
      final at = {
        for (final op in ZuraffaPackageEmitter().emit(
          Manifest(
            coreVersion: '8.0.0-dev.34',
            publicSurface: manifest.publicSurface,
            capabilities: manifest.capabilities,
            bridges: manifest.bridges,
          ),
        ))
          op.path: op.content!,
      }['test/smoke_test.dart']!;

      expect(at, contains('ZfaVirtualClock('));
      expect(
        at,
        contains("import 'package:zuraffa/zuraffa_testing.dart';"),
        reason:
            'a dev.34 target must reach the virtual clock through the '
            "facade's testing barrel, never package:zuraffa_core/testing.dart "
            'directly',
      );
      expect(
        at,
        isNot(contains("import 'package:zuraffa_core/testing.dart';")),
        reason: 'a Layer 3 consumer sees one facade surface (issue #619)',
      );
      expect(
        below,
        isNot(contains("import 'package:zuraffa/zuraffa_testing.dart';")),
        reason:
            'below dev.34 the runtime barrel still exports the clock, so the '
            'testing import would be unused',
      );
      expect(
        below,
        isNot(contains("import 'package:zuraffa_core/testing.dart';")),
        reason:
            'below dev.34 the runtime barrel still exports it, so the '
            'import would be unused',
      );
      for (final source in [below, at]) {
        expect(
          source,
          isNot(contains("import 'package:zuraffa_core/runtime.dart';")),
          reason:
              'the facade barrel re-exports the runtime surface (#553), so a '
              'direct import is an unnecessary_import',
        );
        expect(
          source,
          isNot(contains("import 'package:zuraffa_core/durable.dart';")),
          reason: 'the facade barrel re-exports the durable surface (#553)',
        );
      }
    });

    test('a selection without the testing axis emits no durable acceptance '
        'on a testing-barrel kernel', () {
      final smoke = {
        for (final op in ZuraffaPackageEmitter().emit(
          Manifest(
            coreVersion: '8.0.0-dev.34',
            publicSurface: manifest.publicSurface,
            capabilities: manifest.capabilities,
            bridges: manifest.bridges,
          ),
          axes: <SelfHostAxis>{SelfHostAxis.persistence},
        ))
          op.path: op.content!,
      }['test/smoke_test.dart']!;

      // `ZfaVirtualClock` lives in the kernel testing barrel on dev.34+, which
      // the facade exposes only through `zuraffa_testing.dart` (testing axis).
      // A selection without that axis cannot import it, so the durable
      // acceptance is omitted rather than emitted against a missing barrel.
      expect(smoke, isNot(contains('zuraffa_testing.dart')));
      expect(smoke, isNot(contains('ZfaVirtualClock')));
      expect(smoke, contains('ZfaContext.root()'));
    });

    test('the smoke test drives a durable task through kill and resume', () {
      final smoke = emitMap()['test/smoke_test.dart']!;

      expect(smoke, contains('InMemoryTaskStorage()'));
      expect(smoke, contains('ZfaTaskRunner('));
      expect(smoke, contains('resumeAll('));
      expect(smoke, contains('ZfaVirtualClock('));
      // The kill is a fault-injected checkpoint write, and the resume asserts
      // the committed phase was replayed rather than re-executed.
      expect(smoke, contains('simulated process kill'));
      expect(smoke, contains('ZfaTaskStatus.completed'));
    });

    // WORKAROUND(release-82-format-drift): https://github.com/arrrrny/zuraffa_codegen/issues/2788 — .workarounds/release-82-format-drift/workaround.md
    test(
      'the emitted kill-resume assertion matches the dev.73+ typed runtime',
      () {
        // The kill is injected at the commit phase's pending checkpoint save.
        // Before dev.73 the public ZfaTaskRunner.runOrResume let that boundary
        // throw escape, so the emitted expectation was a StateError throw;
        // dev.73+ converts it into an AppFailure Err in the public runOrResume
        // `on Object` catch (AppFailure.from), so the expectation must be the
        // typed failure from dev.73 on (issue #2743).
        Manifest manifestAt(String coreVersion) => Manifest(
          coreVersion: coreVersion,
          publicSurface: manifest.publicSurface,
          capabilities: manifest.capabilities,
          bridges: manifest.bridges,
        );
        String smokeFor(String coreVersion) => {
          for (final op in ZuraffaPackageEmitter().emit(
            manifestAt(coreVersion),
          ))
            op.path: op.content!,
        }['test/smoke_test.dart']!;

        final modern = smokeFor('8.0.0-dev.75');
        expect(modern, isNot(contains('throwsA(isA<StateError>())')));
        expect(modern, contains('isA<UnexpectedFailure>'));
        expect(modern, contains('simulated process kill'));

        // Negative control: below dev.73 the smoke template follows PR #2763
        // (`firstRun.isErr`), matching `full_emission.smoke_test.txt`.
        final legacy = smokeFor('8.0.0-dev.72');
        expect(legacy, contains('expect(firstRun.isErr, isTrue);'));
        expect(legacy, isNot(contains('isA<UnexpectedFailure>')));
      },
    );

    test(
      'the smoke test proves a retryable failure retries only that phase',
      () {
        final smoke = emitMap()['test/smoke_test.dart']!;

        // A declared policy reaches the task, the due-resume path drives it,
        // and the committed phase is never re-fetched.
        expect(smoke, contains('ZfaTaskRetryPolicy.linear('));
        expect(smoke, contains('resumeDue('));
        expect(smoke, contains('AppFailure.network('));
        expect(smoke, contains("<String>['fetch', 'parse', 'parse']"));
      },
    );

    test('the smoke test asserts a compensated phase ran', () {
      final smoke = emitMap()['test/smoke_test.dart']!;

      expect(smoke, contains('compensate:'));
      expect(smoke, contains('ZfaCheckpointStatus.compensated'));
    });

    test('the smoke test imports only what the emitted pubspec declares', () {
      final files = emitMap();
      final pubspec = loadYaml(files['pubspec.yaml']!) as YamlMap;
      final declared = <String>{
        ...(pubspec['dependencies'] as YamlMap).keys.cast<String>(),
        ...(pubspec['dev_dependencies'] as YamlMap).keys.cast<String>(),
        'zuraffa',
      };
      final imported = RegExp(r"""import\s+'package:([^/']+)/""")
          .allMatches(files['test/smoke_test.dart']!)
          .map((match) => match.group(1)!)
          .toSet();

      expect(imported.difference(declared), isEmpty);
    });
  });

  group('the web barrel', () {
    // The emitter composition, keyed by manifest (the local emitMap closure in
    // this file is scoped to the durable-smoke group; this group needs its own).
    Map<String, String> emitFor(Manifest m) => {
      for (final op in ZuraffaPackageEmitter().emit(m)) op.path: op.content!,
    };

    // The symbol -> emitting-module map, discovered from the real emission and
    // pinned here: a symbol with no module fails the test loudly instead of
    // silently shrinking the web barrel.
    const symbolModules = <String, String>{
      'InMemoryKeyValueStoreProvider':
          'src/data/providers/in_memory_key_value_store_provider.dart',
      'InMemorySessionProvider':
          'src/data/providers/in_memory_session_provider.dart',
      'PersistedSessionProvider':
          'src/data/providers/persisted_session_provider.dart',
      'MapI18nProvider': 'src/data/providers/map_i18n_provider.dart',
      'ClockSchedulerProvider':
          'src/data/providers/clock_scheduler_provider.dart',
      'SystemClockProvider': 'src/data/providers/system_clock_provider.dart',
      'VirtualClockProvider': 'src/data/providers/virtual_clock_provider.dart',
      'SeededRandomIdProvider':
          'src/data/providers/seeded_random_id_provider.dart',
      'UuidRandomIdProvider': 'src/data/providers/uuid_random_id_provider.dart',
      'Sha256CryptoHashProvider':
          'src/data/providers/sha256_crypto_hash_provider.dart',
      'ZfaContainer': 'src/di/zfa_container.dart',
      'InProcessZfaLink': 'src/link/in_process_zfa_link.dart',
      'InMemoryStoreDataSource':
          'src/persistence/in_memory_store_datasource.dart',
      'ZfaConnectivityProvider': 'src/runtime/zfa_connectivity_provider.dart',
      'ZfaMarketContextProvider':
          'src/runtime/zfa_market_context_provider.dart',
      'GraphQLSyncTransport': 'src/sync/graphql_sync_transport.dart',
      'HttpJsonSyncTransport': 'src/sync/http_json_sync_transport.dart',
      'InMemorySyncTransport': 'src/sync/in_memory_sync_transport.dart',
      'ZfaSyncCoordinator': 'src/sync/zfa_sync_coordinator.dart',
      'ZfaSyncReport': 'src/sync/zfa_sync_report.dart',
      'version': 'src/version.dart',
    };

    // The issue's ground truth: the 11 VM-only modules (13 import lines) plus
    // the 3 persistence modules blocked transitively via persistent_rows.dart.
    const vmOnlyModules = <String>[
      'src/data/providers/process_idempotency_owner_provider.dart',
      'src/di/zuraffa_bootstrap.dart',
      'src/infrastructure/durable/jsonl_durable_storage.dart',
      'src/infrastructure/durable/sqlite_durable_storage.dart',
      'src/link/isolate_zfa_link.dart',
      'src/link/socket_zfa_link.dart',
      'src/persistence/persistent_rows.dart',
      'src/runtime/zfa_app_version_gate_provider.dart',
      'src/runtime/zfa_compute_pool_provider.dart',
      'src/runtime/zfa_feature_flag_provider.dart',
      'src/runtime/zfa_flight_recorder_provider.dart',
      'src/persistence/persistent_store_adapter.dart',
      'src/persistence/file_wal_store_datasource.dart',
      'src/persistence/sqlite_store_datasource.dart',
    ];

    Manifest symbolManifest() => Manifest(
      coreVersion: '8.0.0-dev.1',
      publicSurface: ['Result', 'ZfaContext'],
      capabilities: const [
        CapabilityDescriptor(name: 'clock'),
        CapabilityDescriptor(name: 'crypto_hash'),
        CapabilityDescriptor(name: 'i18n'),
        CapabilityDescriptor(name: 'random_id'),
        CapabilityDescriptor(name: 'session'),
        CapabilityDescriptor(name: 'key_value_store'),
        CapabilityDescriptor(name: 'scheduler'),
        CapabilityDescriptor(name: 'idempotency_owner'),
      ],
      bridges: const <WidgetBridgeDescriptor>[],
    );

    test('the full emission carries lib/zuraffa_web.dart in sorted path order', () {
      final ops = ZuraffaPackageEmitter().emit(manifest);
      final paths = ops.map((o) => o.path).toList();
      expect(paths, contains('lib/zuraffa_web.dart'));
      expect(
        paths,
        orderedEquals(List<String>.from(paths)..sort()),
        reason: 'file operations must be emitted in sorted path order',
      );
      final web = ops
          .firstWhere((o) => o.path == 'lib/zuraffa_web.dart')
          .content!;
      expect(
        web,
        startsWith(
          '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
          '// proof.v2 | package:zuraffa | layer:3 | source:zuraffa_core@${manifest.coreVersion}\n',
        ),
      );
    });

    test('the web barrel exports every required pure-Dart symbol and no VM-only module', () {
      final files = emitFor(symbolManifest());
      final web = files['lib/zuraffa_web.dart']!;
      for (final entry in symbolModules.entries) {
        final module = entry.value;
        expect(
          web,
          contains("export '$module';"),
          reason: 'the web barrel must export $module (${entry.key})',
        );
        expect(
          files['lib/$module'],
          isNotNull,
          reason: '$module is not emitted',
        );
        expect(
          RegExp(
            // #2650: the umbrella re-exports core's genuinely-identical
            // ZfaContainer through a re-export shim (src/di/zfa_container.dart),
            // so the module file provides the symbol by re-export, not a local
            // declaration. Accept either a declaration or a re-export of the
            // symbol; the web barrel must still reach it through this module.
            '(?:class|mixin|enum|extension|typedef)\\s+${RegExp.escape(entry.key)}\\b'
            '|^(?:const|final|late)\\s+[^\n;]*\\b${RegExp.escape(entry.key)}\\s*='
            "|^export\\s+'[^']*'\\s+show\\s+[^;]*\\b${RegExp.escape(entry.key)}\\b",
            multiLine: true,
          ).hasMatch(files['lib/$module']!),
          isTrue,
          reason: '$module must declare or re-export ${entry.key}',
        );
      }
      for (final module in vmOnlyModules) {
        expect(
          web,
          isNot(contains("export '$module';")),
          reason: 'the web barrel must not export VM-only $module',
        );
      }
      expect(web, isNot(contains('test/smoke_test.dart')));
      expect(web, isNot(contains('pubspec')));
    });

    test('every export of the web barrel is free of forbidden imports directly and transitively', () {
      final files = emitFor(symbolManifest());
      final web = files['lib/zuraffa_web.dart']!;
      final modules = relativeExports(web);
      expect(modules, isNotEmpty);
      for (final module in modules) {
        expect(
          files['lib/$module'],
          isNotNull,
          reason: '$module is not an emitted module',
        );
        expect(
          isWebSafe(files, module),
          isTrue,
          reason: '$module (directly exported) is not web-safe',
        );
      }
    });

    test('the web barrel is the runtime barrel minus exactly the impure modules', () {
      final files = emitFor(symbolManifest());
      final mainModules = relativeExports(files['lib/zuraffa.dart']!);
      final webModules = relativeExports(files['lib/zuraffa_web.dart']!);
      expect(webModules, isNotEmpty);
      // Every web module is a runtime module and is pure.
      for (final module in webModules) {
        expect(
          mainModules,
          contains(module),
          reason: '$module is in the web barrel but not the runtime barrel',
        );
        expect(
          isWebSafe(files, module),
          isTrue,
          reason: '$module leaked into the web barrel impure',
        );
      }
      // No pure runtime module is missing from the web barrel, and every
      // runtime module the web barrel omits is genuinely impure.
      for (final module in mainModules) {
        final inWeb = webModules.contains(module);
        expect(
          inWeb,
          isWebSafe(files, module),
          reason:
              '$module is pure but missing from the web barrel, or impure but present',
        );
      }
      expect(
        webModules,
        isNot(contains('src/persistence/persistent_rows.dart')),
      );
      expect(webModules, isNot(contains('src/di/zuraffa_bootstrap.dart')));
    });
  });
}
