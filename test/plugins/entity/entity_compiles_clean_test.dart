import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

import '../../support/compiles_clean_gate.dart';

/// Compiles-clean gate for the entity emitter (AGENTS.md rule 15).
///
/// The plugin suite asserts substrings and the emitted shape, which is syntax
/// at best: an annotation argument zorphy does not accept, an `implements`
/// branch with no matching declaration, or a `part` directive that names the
/// wrong stem would all still pass it. This gate writes the emitter's real
/// output into a throwaway package that resolves the actual `zorphy_annotation`
/// and runs `dart analyze` over it.
///
/// The `.zorphy.dart` part is supplied as an empty `part of` file: it is
/// zorphy's generated output, not this emitter's, and the gate is about the
/// source the emitter writes.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_entity_compiles_'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('emitted @ZorphyValue hierarchy and @ZorphyEntity compile', () async {
    final zorphyAnnotationRoot = _packageRoot('zorphy_annotation');
    // The emitted intent family carries its reaction codec, whose interface
    // is the kernel's: the gate resolves the real zuraffa_core, exactly as the
    // bootstrap gate does, so a renamed or moved interface fails here.
    final zuraffaCoreRoot = _packageRoot('zuraffa_core');
    if (zorphyAnnotationRoot == null || zuraffaCoreRoot == null) {
      markTestSkipped(
        'zorphy_annotation or zuraffa_core package root not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved '
        'dependencies',
      );
      return;
    }

    final plugin = EntityPlugin(entities: _valueHierarchySpecs());

    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: InMemoryFileSystem()),
    );
    final files = _entityValueHierarchyFiles(
      plan,
      zorphyAnnotationRoot,
      zuraffaCoreRoot,
      coreOnly: false,
    );

    final report = await PooledCompilesCleanGate(
      processes: const LocalZfaProcessManager(),
      workspace: temp,
      concurrency: 1,
    ).run([CompilesCleanFixture(name: 'entity_value_hierarchy', files: files)]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason: 'emitted output does not compile:\n${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  });

  test('the gated (dev.68) entity output compiles against zuraffa_core alone', () async {
    final zuraffaCoreRoot = _packageRoot('zuraffa_core');
    if (zuraffaCoreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved kernel',
      );
      return;
    }

    final plugin = EntityPlugin(entities: _valueHierarchySpecs());
    // Gated: the root lock pins zuraffa_core 8.0.0-dev.68, so the emitter
    // drops the redundant zorphy_annotation import and references the
    // annotations through the umbrella barrel (zuraffa_core#564). The fixture
    // package carries zuraffa_core and NO zorphy_annotation dependency, so a
    // green analyze proves the gated output compiles against the core barrel
    // alone — the import is not merely absent from the text, it is not needed.
    // No pubspec.yaml is seeded: with no package name the codec emits relative
    // imports (as the normal fixture does), so the only thing this context
    // changes is the locked core version.
    final fs = InMemoryFileSystem()
      ..seed(
        'pubspec.lock',
        'packages:\n'
            '  zuraffa_core:\n'
            '    dependency: "direct main"\n'
            '    version: "8.0.0-dev.68"\n'
            'version: 1\n',
      );
    final plan = await plugin.plan(GenerationContext.create(fileSystem: fs));
    final files = _entityValueHierarchyFiles(
      plan,
      // Placeholder for the normal fixture's zorphy_annotation root: ignored
      // when coreOnly, which is the gated case.
      zuraffaCoreRoot,
      zuraffaCoreRoot,
      coreOnly: true,
    );
    final report =
        await PooledCompilesCleanGate(
          processes: const LocalZfaProcessManager(),
          workspace: temp,
          concurrency: 1,
        ).run([
          CompilesCleanFixture(
            name: 'entity_value_hierarchy_gated',
            files: files,
          ),
        ]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason:
          'gated emitted output does not compile:\n${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  });

  test('the emitted domain-entity test compiles AND passes against real zorphy output', () async {
    final zorphyAnnotationRoot = _packageRoot('zorphy_annotation');
    final testRoot = _packageRoot('test');
    if (zorphyAnnotationRoot == null || testRoot == null) {
      markTestSkipped(
        'zorphy_annotation or test package root not resolvable from '
        'package_config.json — the gate needs the resolved packages',
      );
      return;
    }

    // The checked-in parts are REAL zorphy output for these exact specs: `$User`
    // with String id/name, principalKey #id, and the versioned `$Profile`
    // (schemaVersion 2, migrateWireName #migrateProfile, #525). A live `zorphy
    // build` costs minutes (it AOT-compiles the build script), so the fixtures
    // are committed and regenerated only when zorphy's generated surface moves:
    // the gate then fails on the drift, which is the point.
    final generatedPart = File('test/fixtures/entity_gate/user.zorphy.dart')
        .readAsStringSync();
    final versionedPart = File('test/fixtures/entity_gate/profile.zorphy.dart')
        .readAsStringSync();
    // The composite-key part is also real zorphy output: `$Listing` with
    // `principalKey: [#sellerId, #sku]` (issue #537). Reusing the repository
    // gate's committed part keeps this gate about the emitter, not zorphy.
    final compositePart = File(
      'test/plugins/repository/fixtures/store_listing/entity/listing.zorphy.dart',
    ).readAsStringSync();
    final plugin = EntityPlugin(
      entities: [
        EntitySpec(
          name: 'User',
          principalKey: ['id'],
          fields: const [
            PatternField(name: 'id', type: 'String'),
            PatternField(name: 'name', type: 'String'),
          ],
        ),
        EntitySpec(
          name: 'Profile',
          principalKey: ['profileId'],
          fields: const [PatternField(name: 'profileId', type: 'String')],
          schemaVersion: 2,
          migrateWireName: 'migrateProfile',
        ),
        EntitySpec(
          name: 'Listing',
          principalKey: ['sellerId', 'sku'],
          fields: const [
            PatternField(name: 'sellerId', type: 'String'),
            PatternField(name: 'sku', type: 'String'),
            PatternField(name: 'title', type: 'String'),
          ],
        ),
      ],
    );
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: InMemoryFileSystem()),
    );
    final files = <String, String>{
      'pubspec.yaml':
          'name: fixture_app\n'
          'environment:\n'
          '  sdk: ^3.13.0\n'
          'dependencies:\n'
          '  zorphy_annotation:\n'
          '    path: ${zorphyAnnotationRoot.path}\n'
          'dev_dependencies:\n'
          '  test:\n'
          '    path: ${testRoot.path}\n',
      'lib/src/domain/entities/user/user.zorphy.dart': generatedPart,
      'lib/src/domain/entities/profile/profile.zorphy.dart': versionedPart,
      'lib/src/domain/entities/listing/listing.zorphy.dart': compositePart,
      'lib/migrations/profile_migrate.dart': '''
Map<String, Object?> migrateProfile(Map<String, Object?> raw, int fromVersion) {
  final migrated = Map<String, Object?>.of(raw);
  migrated['schemaVersion'] = 2;
  return migrated;
}
''',
      for (final operation in plan.operations)
        operation.path: operation.content!,
    };

    const processes = LocalZfaProcessManager();
    final report = await PooledCompilesCleanGate(
      processes: processes,
      workspace: temp,
      concurrency: 1,
      fixtureTimeout: const Duration(seconds: 240),
    ).run([CompilesCleanFixture(name: 'entity_test', files: files)]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason: 'emitted test does not compile:\n${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());

    // Compiling is not passing: the rows assert the real generated surface,
    // so a wrong assertion (a renamed getter, a changed principalKey shape)
    // must be red here, not green-by-analyzer.
    final run = await processes.run(Platform.resolvedExecutable, const [
      'test',
    ], workingDirectory: outcome.project);
    expect(
      run.exitCode,
      0,
      reason: 'the emitted test does not pass:\n${run.stdout}\n${run.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('the emitted intent boundary test compiles AND passes against real '
      'zorphy output', () async {
    final zorphyAnnotationRoot = _packageRoot('zorphy_annotation');
    final zuraffaCoreRoot = _packageRoot('zuraffa_core');
    final testRoot = _packageRoot('test');
    if (zorphyAnnotationRoot == null ||
        zuraffaCoreRoot == null ||
        testRoot == null) {
      markTestSkipped(
        'zorphy_annotation, zuraffa_core or test package root not resolvable '
        'from package_config.json — the gate needs the resolved packages',
      );
      return;
    }

    // Checked-in REAL zorphy output for the exact specs below (issue #633),
    // regenerated only when zorphy's intent surface moves: the gate then fails
    // on the drift, which is the point.
    final generatedPart = File(
      'test/fixtures/intent_gate/agent_session_intent.zorphy.dart',
    ).readAsStringSync();
    // A standalone intent is its own root and leaf; its checked-in zorphy
    // output is what proves the emitted test does not assert a
    // missing-discriminator rejection its concrete-leaf fromWire cannot make.
    final standalonePart = File(
      'test/fixtures/intent_gate/ping_intent.zorphy.dart',
    ).readAsStringSync();
    const path = 'lib/src/intent/agent_session_intent.dart';
    final plugin = EntityPlugin(
      entities: const [
        EntitySpec(
          name: 'AgentSessionIntent',
          archetype: ZorphyArchetype.intent,
          path: path,
          discriminator: 'kind',
          intentName: 'agentSession',
          explicitSubTypes: ['SessionStarted', 'SessionEnded'],
          fields: [PatternField(name: 'sessionId', type: 'String')],
        ),
        EntitySpec(
          name: 'SessionStarted',
          archetype: ZorphyArchetype.intent,
          path: path,
          implementsType: 'AgentSessionIntent',
          intentName: 'sessionStarted',
          replaySafe: true,
          fields: [PatternField(name: 'id', type: 'String')],
        ),
        EntitySpec(
          name: 'SessionEnded',
          archetype: ZorphyArchetype.intent,
          path: path,
          implementsType: 'AgentSessionIntent',
          intentName: 'sessionEnded',
          replaySafe: true,
          fields: [PatternField(name: 'reason', type: 'String')],
        ),
      ],
    );
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: InMemoryFileSystem()),
    );

    const standalonePath = 'lib/src/intent/ping_intent.dart';
    final standalonePlan = await EntityPlugin(
      entities: const [
        EntitySpec(
          name: 'Ping',
          archetype: ZorphyArchetype.intent,
          path: standalonePath,
          fields: [PatternField(name: 'label', type: 'String')],
        ),
      ],
    ).plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));

    String pubspec() =>
        'name: intent_gate\n'
        'environment:\n'
        '  sdk: ^3.13.0\n'
        'dependencies:\n'
        '  zorphy_annotation:\n'
        '    path: ${zorphyAnnotationRoot.path}\n'
        '  zuraffa_core:\n'
        '    path: ${zuraffaCoreRoot.path}\n'
        'dependency_overrides:\n'
        '  zorphy_annotation:\n'
        '    path: ${zorphyAnnotationRoot.path}\n'
        'dev_dependencies:\n'
        '  test:\n'
        '    path: ${testRoot.path}\n';
    // zorphy#1093: the generated root descriptor carries an unused `tag`
    // local. It is zorphy's output, not this emitter's, so the gate ignores
    // that one diagnostic instead of reading it as a failure of the test.
    const analysisOptions =
        'analyzer:\n'
        '  errors:\n'
        '    unused_local_variable: ignore\n';
    final files = <String, String>{
      'pubspec.yaml': pubspec(),
      '${path.substring(0, path.length - 5)}.zorphy.dart': generatedPart,
      'analysis_options.yaml': analysisOptions,
      for (final operation in plan.operations)
        operation.path: operation.content!,
    };
    final standaloneFiles = <String, String>{
      'pubspec.yaml': pubspec(),
      '${standalonePath.substring(0, standalonePath.length - 5)}.zorphy.dart':
          standalonePart,
      'analysis_options.yaml': analysisOptions,
      for (final operation in standalonePlan.operations)
        operation.path: operation.content!,
    };

    const processes = LocalZfaProcessManager();
    final report =
        await PooledCompilesCleanGate(
          processes: processes,
          workspace: temp,
          concurrency: 1,
          fixtureTimeout: const Duration(seconds: 240),
        ).run([
          CompilesCleanFixture(name: 'intent_test', files: files),
          CompilesCleanFixture(
            name: 'intent_test_standalone',
            files: standaloneFiles,
          ),
        ]);

    for (final outcome in report.outcomes) {
      expect(
        outcome.pubGet?.exitCode,
        0,
        reason:
            '${outcome.name}: dart pub get failed:\n'
            '${outcome.pubGet?.stderr}',
      );
      expect(
        outcome.analyze?.exitCode,
        0,
        reason:
            '${outcome.name}: emitted intent test does not compile:\n'
            '${outcome.analyze?.stdout}',
      );

      // Compiling is not passing: the rows assert the real generated intent
      // surface, so a wrong assertion must be red here, not green-by-analyzer.
      final run = await processes.run(Platform.resolvedExecutable, const [
        'test',
      ], workingDirectory: outcome.project);
      expect(
        run.exitCode,
        0,
        reason:
            '${outcome.name}: the emitted intent test does not pass:\n'
            '${run.stdout}\n${run.stderr}',
      );
    }
    expect(report.passed, isTrue, reason: report.describe());
  }, timeout: const Timeout(Duration(minutes: 8)));

  test(
    'the emitted Flutter-harness test compiles AND passes under flutter_test',
    () async {
      final zorphyAnnotationRoot = _packageRoot('zorphy_annotation');
      final flutter = _flutterExecutable();
      if (zorphyAnnotationRoot == null || flutter == null) {
        markTestSkipped(
          'zorphy_annotation or the Flutter SDK is not available — the '
          'Flutter-harness gate needs both (CI configures Flutter)',
        );
        return;
      }

      // The same real zorphy output as the pure-Dart gate above: the harness
      // import is what differs, and only a real Flutter package resolves it
      // (a substring assertion is syntax, never semantics).
      final generatedPart = File('test/fixtures/entity_gate/user.zorphy.dart')
          .readAsStringSync();
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'User',
            principalKey: ['id'],
            fields: const [
              PatternField(name: 'id', type: 'String'),
              PatternField(name: 'name', type: 'String'),
            ],
          ),
        ],
      );
      final pubspec =
          'name: fixture_app\n'
          'environment:\n'
          '  sdk: ^3.13.0\n'
          'dependencies:\n'
          '  flutter:\n'
          '    sdk: flutter\n'
          '  zorphy_annotation:\n'
          '    path: ${zorphyAnnotationRoot.path}\n'
          'dev_dependencies:\n'
          '  flutter_test:\n'
          '    sdk: flutter\n';
      final plan = await plugin.plan(
        GenerationContext.create(
          fileSystem: InMemoryFileSystem()..seed('pubspec.yaml', pubspec),
        ),
      );
      final files = <String, String>{
        'pubspec.yaml': pubspec,
        'lib/src/domain/entities/user/user.zorphy.dart': generatedPart,
        for (final operation in plan.operations)
          operation.path: operation.content!,
      };

      final project = Directory('${temp.path}/entity_test_flutter')
        ..createSync(recursive: true);
      for (final entry in files.entries) {
        final file = File('${project.path}/${entry.key}')
          ..parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }

      const processes = LocalZfaProcessManager();
      final pubGet = await processes.run(flutter, const [
        'pub',
        'get',
      ], workingDirectory: project.path);
      expect(
        pubGet.exitCode,
        0,
        reason: 'flutter pub get failed:\n${pubGet.stderr}',
      );
      final analyze = await processes.run(flutter, const [
        'analyze',
      ], workingDirectory: project.path);
      expect(
        analyze.exitCode,
        0,
        reason: 'emitted Flutter test does not compile:\n${analyze.stdout}',
      );
      final run = await processes.run(flutter, const [
        'test',
      ], workingDirectory: project.path);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted test does not pass under flutter_test:\n'
            '${run.stdout}\n${run.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}

/// The `flutter` executable from `FLUTTER_ROOT` or `PATH`, or `null` when the
/// host has no Flutter SDK (the gate is then skipped, never failed).
String? _flutterExecutable() {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null && root.isNotEmpty) {
    final candidate = '$root/bin/flutter';
    if (File(candidate).existsSync()) return candidate;
  }
  final path = Platform.environment['PATH'] ?? '';
  for (final directory in path.split(':')) {
    if (directory.isEmpty) continue;
    final candidate = '$directory/flutter';
    if (File(candidate).existsSync()) return candidate;
  }
  return null;
}

/// Resolves a package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _packageRoot(String name) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is! Map || entry['name'] != name) continue;
    final uri = entry['rootUri'] as String?;
    if (uri == null) return null;
    // `rootUri` is resolved against the config file's own directory: pub writes
    // RELATIVE URIs for path dependencies (the root package itself is "../"),
    // so a bare path would otherwise be read relative to the process CWD and
    // the gate would silently skip.
    final dir = Directory(config.parent.uri.resolve(uri).toFilePath());
    return dir.existsSync() ? dir : null;
  }
  return null;
}

/// The value-hierarchy entity specs both compiles-clean fixtures emit, shared
/// so the normal and gated (dev.68) fixtures can't drift.
List<EntitySpec> _valueHierarchySpecs() => [
  EntitySpec(
    name: 'UiNode',
    archetype: ZorphyArchetype.value,
    path: 'lib/src/ast/ui_node.dart',
    discriminator: 'nodeType',
    explicitSubTypes: const ['LayoutUiNode', 'DisplayUiNode'],
    fields: const [PatternField(name: 'contractId', type: 'String')],
  ),
  EntitySpec(
    name: 'LayoutUiNode',
    archetype: ZorphyArchetype.value,
    path: 'lib/src/ast/ui_node.dart',
    implementsType: 'UiNode',
    fields: const [PatternField(name: 'children', type: 'List<UiNode>')],
  ),
  EntitySpec(
    name: 'DisplayUiNode',
    archetype: ZorphyArchetype.value,
    path: 'lib/src/ast/ui_node.dart',
    implementsType: 'UiNode',
  ),
  EntitySpec(
    name: 'StackUiNode',
    archetype: ZorphyArchetype.value,
    // A branch path override must not split the hierarchy: the emitted
    // `implements $LayoutUiNode` is library-local.
    path: 'lib/src/ast/stack_ui_node.dart',
    implementsType: 'LayoutUiNode',
  ),
  EntitySpec(
    name: 'Shape',
    archetype: ZorphyArchetype.union,
    path: 'lib/src/ast/shape.dart',
    discriminator: 'shapeKind',
    // `@ZorphyUnion` accepts only `discriminator`; the emitter gates the
    // argument off or the annotation does not analyze.
    explicitSubTypes: const ['Circle'],
    fields: const [PatternField(name: 'area', type: 'double')],
  ),
  EntitySpec(
    name: 'Ping',
    archetype: ZorphyArchetype.intent,
    path: 'lib/src/ast/ping.dart',
    replaySafe: true,
    fields: const [PatternField(name: 'id', type: 'String')],
  ),
  EntitySpec(
    name: 'UiScreenDocument',
    principalKey: ['screenId'],
    path: 'lib/src/ast/ui_screen_document.dart',
    fields: const [
      PatternField(name: 'screenId', type: 'String'),
      PatternField(name: 'title', type: 'String'),
      PatternField(name: 'tags', type: 'List<String>'),
    ],
    // Both `@ZorphyMock` argument forms must analyze against the real
    // annotation package (issue #616).
    mockSeeds: const {
      'title': MockSeed(preset: 'email'),
      'tags': MockSeed(example: ['seed-a'], hasExample: true),
    },
  ),
  // #498: a field typed by a sibling library is only compilable when
  // that library is imported.
  EntitySpec(
    name: 'ImportProbe',
    archetype: ZorphyArchetype.value,
    path: 'lib/src/ast/import_probe.dart',
    imports: const ['navigation_state.dart'],
    fields: const [PatternField(name: 'state', type: 'NavigationState')],
  ),
];

/// Builds the throwaway package for [plan]: the emitted libraries, their empty
/// `part of` stubs, the ImportProbe sibling, and a pubspec that either carries
/// zorphy_annotation (normal) or zuraffa_core alone (gated, [coreOnly]).
Map<String, String> _entityValueHierarchyFiles(
  GenerationPlan plan,
  Directory zorphyAnnotationRoot,
  Directory zuraffaCoreRoot, {
  required bool coreOnly,
}) {
  final files = <String, String>{
    'pubspec.yaml': _entityPackageYaml(
      zorphyAnnotationRoot,
      zuraffaCoreRoot,
      coreOnly: coreOnly,
    ),
    // The sibling library ImportProbe imports by its relative URI.
    'lib/src/ast/navigation_state.dart': 'final class NavigationState {}\n',
  };
  for (final operation in plan.operations.where(
    (operation) => !operation.path.startsWith('test/'),
  )) {
    files[operation.path] = operation.content!;
    final stem = operation.path.split('/').last.replaceAll('.dart', '');
    // The generated part is zorphy's output, not this emitter's: an empty
    // `part of` file keeps the library analyzable, and the concrete stubs
    // below are the siblings the emitted code refers to (the same ones
    // zorphy would generate from the `$` roots): `UiNode` for the getter,
    // and `Ping` for the reaction codec's `fromWire` / `toWire` /
    // `intentName` delegation.
    files['${operation.path.substring(0, operation.path.length - 5)}.zorphy.dart'] =
        "part of '$stem.dart';\n"
        '${switch (stem) {
          'ui_node' => '\nclass UiNode {}\n',
          'ping' => '\nclass Ping {\n'
              '  static ZorphyBoundaryResult<Ping> fromWire(\n'
              '    Map<String, Object?> raw,\n'
              '  ) => throw UnimplementedError();\n'
              "  String get intentName => 'Ping';\n"
              '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>\n'
              '      <String, Object?>{};\n'
              '}\n',
          _ => '',
        }}';
  }
  return files;
}

/// The fixture pubspec: the normal one pins both packages; the gated one
/// carries zuraffa_core only, so a green analyze proves the gated output does
/// not need `zorphy_annotation` at all.
String _entityPackageYaml(
  Directory zorphyAnnotationRoot,
  Directory zuraffaCoreRoot, {
  required bool coreOnly,
}) {
  if (coreOnly) {
    return 'name: zcg_entity_compiles\n'
        'environment:\n'
        '  sdk: ^3.13.0\n'
        'dependencies:\n'
        '  zuraffa_core:\n'
        '    path: ${zuraffaCoreRoot.path}\n';
  }
  return 'name: zcg_entity_compiles\n'
      'environment:\n'
      '  sdk: ^3.13.0\n'
      'dependencies:\n'
      '  zorphy_annotation:\n'
      '    path: ${zorphyAnnotationRoot.path}\n'
      '  zuraffa_core:\n'
      '    path: ${zuraffaCoreRoot.path}\n'
      'dependency_overrides:\n'
      '  zorphy_annotation:\n'
      '    path: ${zorphyAnnotationRoot.path}\n';
}
