import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

/// A context over the real tree at [root], the way the CLI runs: the plugin
/// reads `pubspec.yaml` through it (package name, Flutter detection).
GenerationContext contextAt(String root) =>
    GenerationContext.create(root: root);

void main() {
  final plugin = EntityPlugin(
    entities: [
      EntitySpec(
        name: 'User',
        principalKey: ['id'],
        fields: const [
          PatternField(name: 'id', type: 'String'),
          PatternField(name: 'name', type: 'String'),
        ],
        intents: [
          IntentSpec(
            name: 'CreateUser',
            fields: const [PatternField(name: 'name', type: 'String')],
          ),
        ],
      ),
    ],
  );

  test('provides the entity capability', () {
    expect(plugin.id, 'entity');
    expect(plugin.provides, {Capability.entity});
  });

  test('emits a zorphy-valid \$Product archetype (issue #122): \$ prefix, '
      'abstract getters, annotation import and .zorphy.dart part', () async {
    final plan = await plugin.plan(context());
    final op = plan.operations.first;
    expect(op.path, 'lib/src/domain/entities/user/user.dart');
    final content = op.content!;
    // Defect 3: the annotation import and the part directive are present.
    expect(
      content,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
    );
    expect(content, contains("part 'user.zorphy.dart';"));
    // Defect 1: the abstract spec carries the `$` prefix.
    expect(content, contains('@ZorphyEntity(principalKey: #id)'));
    expect(content, contains('abstract class \$User'));
    // Defect 2: abstract getters, never concrete final fields / a constructor.
    expect(content, contains('String get id;'));
    expect(content, contains('String get name;'));
    expect(content, isNot(contains('final String id')));
    expect(content, isNot(contains('User(this.id')));
    // A reaction codec belongs to a @ZorphyIntent family; an entity library
    // carries neither the codec nor the kernel import it needs.
    expect(content, isNot(contains('ReactionIntentCodec')));
    expect(
      content,
      isNot(contains("import 'package:zuraffa_core/zuraffa_core.dart';")),
    );
  });

  test('emits @ZorphyIntent with an explicit replaySafe, never legacy v2 or a '
      'nested .zorphy.dart part (issue #122)', () async {
    final content = (await plugin.plan(context())).operations.first.content!;
    // Defect 4: replaySafe is stated explicitly (no default exists upstream).
    expect(content, contains('@ZorphyIntent(replaySafe: false)'));
    expect(content, contains('abstract class \$CreateUser'));
    expect(content, isNot(contains('@Zorphy(')));
  });

  test('honours an explicit replaySafe: true on an intent', () async {
    final plugin = EntityPlugin(
      entities: [
        EntitySpec(
          name: 'Counter',
          principalKey: ['id'],
          fields: const [PatternField(name: 'id', type: 'String')],
          intents: [
            IntentSpec(name: 'Ping', fields: const [], replaySafe: true),
          ],
        ),
      ],
    );
    final content = (await plugin.plan(context())).operations.first.content!;
    expect(content, contains('@ZorphyIntent(replaySafe: true)'));
  });

  test('emits a declared intent name on an attached @ZorphyIntent', () async {
    final plugin = EntityPlugin(
      entities: const [
        EntitySpec(
          name: 'Counter',
          principalKey: ['id'],
          fields: [PatternField(name: 'id', type: 'String')],
          intents: [
            IntentSpec(
              name: 'Increment',
              fields: [],
              intentName: 'counterIncrement',
            ),
          ],
        ),
      ],
    );
    final content = (await plugin.plan(context())).operations.first.content!;
    expect(
      content,
      contains("@ZorphyIntent(replaySafe: false, name: r'counterIncrement')"),
    );
  });

  test('emits a sealed @ZorphyIntent hierarchy and its boundary test (issue #633)', () async {
    const path =
        'lib/src/domain/entities/agent_session_intent/agent_session_intent.dart';
    final plugin = EntityPlugin(
      entities: const [
        EntitySpec(
          name: 'AgentSessionIntent',
          archetype: ZorphyArchetype.intent,
          path: path,
          discriminator: 'kind',
          intentName: 'agentSession',
          explicitSubTypes: ['SessionStarted'],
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
      ],
    );
    final fileSystem = InMemoryFileSystem()
      ..seed('pubspec.yaml', 'name: demo_app\n');
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final library = plan.operations.singleWhere(
      (operation) => operation.path == path,
    );
    expect(
      library.content,
      contains(
        '@ZorphyIntent(\n'
        '  replaySafe: false,\n'
        "  name: r'agentSession',\n"
        "  discriminator: 'kind',\n"
        '  explicitSubTypes: [\$SessionStarted],\n'
        ')',
      ),
    );
    expect(library.content, contains('abstract class \$SessionStarted'));
    expect(library.content, contains('implements \$AgentSessionIntent'));
    // The pure domain library stays declaration-only (ZFA004): the codec is
    // not emitted beside the declarations it encodes, and the kernel import
    // it needs does not leak into the domain library.
    expect(library.content, isNot(contains('ReactionIntentCodec')));
    expect(library.content, isNot(contains('.fromWire(')));
    expect(
      library.content,
      isNot(contains("import 'package:zuraffa_core/zuraffa_core.dart';")),
    );
    // The issue's first gate: `zfa doctor` grades ZFA004 over the emitted
    // library at its real domain path.
    expect(
      const BoundaryHygieneAuditor()
          .auditSource(source: library.content!, filePath: path)
          .where((violation) => violation.code == 'ZFA004'),
      isEmpty,
    );
    final test = plan.operations.singleWhere(
      (operation) => operation.path == 'test/domain/entities/agent_session_intent/agent_session_intent_test.dart',
    );
    expect(test.content, contains("group('AgentSessionIntent'"));
    expect(test.content, contains('SessionStartedMockData.single()'));
    expect(
      test.content,
      contains('AgentSessionIntent.fromWire(intent.toWire())'),
    );
    expect(test.content, isNot(contains('ReactionIntentCodec')));

    // The codec lives at the data boundary, as its own library with the
    // paired test pinning its round trip and refusals.
    const codecPath =
        'lib/src/data/reaction/agent_session_intent_reaction_intent_codec.dart';
    final codec = plan.operations.singleWhere(
      (operation) => operation.path == codecPath,
    );
    expect(
      codec.content,
      contains('final class AgentSessionIntentReactionIntentCodec'),
    );
    expect(codec.content, contains('implements ZfaReactionIntentCodec'));
    expect(
      codec.content,
      contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
    );
    expect(
      codec.content,
      contains(
        "import 'package:demo_app/src/domain/entities/agent_session_intent/"
        "agent_session_intent.dart';",
      ),
    );
    final codecTest = plan.operations.singleWhere(
      (operation) =>
          operation.path ==
          'test/data/reaction/'
              'agent_session_intent_reaction_intent_codec_test.dart',
    );
    expect(
      codecTest.content,
      contains('AgentSessionIntentReactionIntentCodec()'),
    );
    expect(
      codecTest.content,
      contains('codec.decode(codec.intentName(intent), wire)'),
    );
    expect(codecTest.content, contains('throwsArgumentError'));
    expect(
      codecTest.content,
      contains(
        "import 'package:demo_app/src/domain/entities/agent_session_intent/"
        "agent_session_intent.dart';",
      ),
    );
    expect(
      codecTest.content,
      contains(
        "import 'package:demo_app/src/data/reaction/"
        "agent_session_intent_reaction_intent_codec.dart';",
      ),
    );
  });

  test('resolves a backslashy entity path to the POSIX package URI '
      '(zuraffa_codegen#2068)', () async {
    const backslashPath =
        r'lib\src\domain\entities\import_probe\import_probe.dart';
    final fileSystem = InMemoryFileSystem()
      ..seed('pubspec.yaml', 'name: demo_app\n');
    final plugin = EntityPlugin(
      entities: const [
        EntitySpec(
          name: 'ImportProbe',
          archetype: ZorphyArchetype.intent,
          path: backslashPath,
          discriminator: 'kind',
          intentName: 'importProbe',
        ),
      ],
    );
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final codec = plan.operations.singleWhere(
      (operation) =>
          operation.path ==
          'lib/src/data/reaction/'
              'import_probe_reaction_intent_codec.dart',
    );
    // The codec imports the intent library by its POSIX package URI even
    // though the entity path carries Windows separators: the old code took
    // the relative-import branch (p.isWithin on a POSIX host does not split
    // '\') and emitted a backslash-laden relative path.
    expect(
      codec.content,
      contains(
        "import 'package:demo_app/src/domain/entities/import_probe/"
        'import_probe.dart\';',
      ),
    );
  });

  test(
    'a doubled domain segment in a durable-referenced single-intent path is '
    'normalized before the codec URI and the library path (issue #2499)',
    () async {
      const doubledPath =
          'lib/src/domain/domain/intents/place_order_intent.dart';
      const correctPath = 'lib/src/domain/intents/place_order_intent.dart';
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: demo_app\n');
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'PlaceOrderIntent',
            archetype: ZorphyArchetype.intent,
            path: doubledPath,
            discriminator: 'kind',
            intentName: 'place_order',
          ),
        ],
      );
      final plan = await plugin.plan(
        GenerationContext.create(fileSystem: fileSystem),
      );
      // The intent library is emitted at the real single-domain path, not the
      // doubled one the durable resolution handed the codec root.
      final library = plan.operations.singleWhere(
        (operation) => operation.path == correctPath,
      );
      expect(library.content, contains(r'abstract class $PlaceOrderIntent'));
      // The codec imports the intent at the corrected single-domain path, and
      // never at the doubled path that does not exist.
      final codec = plan.operations.singleWhere(
        (operation) =>
            operation.path ==
            'lib/src/data/reaction/'
                'place_order_intent_reaction_intent_codec.dart',
      );
      expect(
        codec.content,
        contains(
          "import 'package:demo_app/src/domain/intents/"
          'place_order_intent.dart\'',
        ),
      );
      expect(codec.content, isNot(contains('domain/domain')));
    },
  );

  test('an empty entity list plans no operations', () async {
    final plan = await EntityPlugin(entities: const []).plan(context());
    expect(plan.operations, isEmpty);
  });

  test(
    'no codec for an intent family rooted at a non-intent archetype',
    () async {
      const path = 'lib/src/domain/entities/session.dart';
      final plugin = EntityPlugin(
        entities: const [
          EntitySpec(
            name: 'Session',
            path: path,
            fields: [PatternField(name: 'id', type: 'String')],
          ),
          EntitySpec(
            name: 'Started',
            archetype: ZorphyArchetype.intent,
            path: path,
            implementsType: 'Session',
            replaySafe: true,
          ),
        ],
      );
      final plan = await plugin.plan(context());
      expect(
        plan.operations.map((operation) => operation.path),
        isNot(anyElement(contains('reaction'))),
      );
      expect(
        plan.operations
            .singleWhere((operation) => operation.path == path)
            .content,
        isNot(contains('ReactionIntentCodec')),
      );
    },
  );

  test('emission is deterministic', () async {
    final first = (await plugin.plan(context())).operations;
    final second = (await plugin.plan(context())).operations;
    expect(
      first.map((operation) => operation.path),
      second.map((operation) => operation.path),
    );
    expect(
      first.map((operation) => operation.content),
      second.map((operation) => operation.content),
    );
  });

  test(
    'emits the paired domain-entity test beside the entity library',
    () async {
      final plan = await plugin.plan(context());
      final test = plan.operations.singleWhere(
        (operation) =>
            operation.path == 'test/domain/entities/user/user_test.dart',
      );
      expect(test.content, contains("group('User'"));
      expect(test.content, contains('UserMockData.single()'));
    },
  );

  test('imports the paired test by package when the session declares a '
      'pubspec name', () async {
    final fileSystem = InMemoryFileSystem()
      ..seed('pubspec.yaml', 'name: browser_core\n');
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final test = plan.operations.singleWhere(
      (operation) =>
          operation.path == 'test/domain/entities/user/user_test.dart',
    );
    expect(
      test.content,
      contains(
        "import 'package:browser_core/src/domain/entities/user/user.dart';",
      ),
    );
  });

  test('emits flutter_test in a package that declares the Flutter SDK '
      '(issue #495)', () async {
    final fileSystem = InMemoryFileSystem()
      ..seed(
        'pubspec.yaml',
        'name: browser_core\n'
            'dependencies:\n'
            '  flutter:\n'
            '    sdk: flutter\n',
      );
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final test = plan.operations.singleWhere(
      (operation) =>
          operation.path == 'test/domain/entities/user/user_test.dart',
    );
    expect(
      test.content,
      contains("import 'package:flutter_test/flutter_test.dart';"),
    );
    expect(test.content, isNot(contains("import 'package:test/test.dart';")));
  });

  test(
    'emits flutter_test for a Flutter plugin manifest (issue #495)',
    () async {
      final fileSystem = InMemoryFileSystem()
        ..seed(
          'pubspec.yaml',
          'name: browser_core\n'
              'flutter:\n'
              '  plugin:\n'
              '    platforms:\n'
              '      android:\n'
              '        package: com.example\n',
        );
      final plan = await plugin.plan(
        GenerationContext.create(fileSystem: fileSystem),
      );
      final test = plan.operations.singleWhere(
        (operation) =>
            operation.path == 'test/domain/entities/user/user_test.dart',
      );
      expect(
        test.content,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
    },
  );

  test('detects the Flutter SDK through a parsed pubspec, not a line regex '
      '(issue #495): inline comment and flow-style map', () async {
    final fileSystem = InMemoryFileSystem()
      ..seed(
        'pubspec.yaml',
        'name: browser_core\n'
            'dependencies: {flutter: {sdk: flutter}} # pinned\n',
      );
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: fileSystem),
    );
    final test = plan.operations.singleWhere(
      (operation) =>
          operation.path == 'test/domain/entities/user/user_test.dart',
    );
    expect(
      test.content,
      contains("import 'package:flutter_test/flutter_test.dart';"),
    );
  });

  test('an unreadable pubspec is not a Flutter package (issue #495)', () async {
    final temp = Directory.systemTemp.createTempSync('zcg_pubspec_');
    addTearDown(() => temp.deleteSync(recursive: true));
    // A directory named pubspec.yaml exists but cannot be read as a file: the
    // documented contract is that an unreadable pubspec falls back to the
    // plain `test` harness rather than throwing.
    Directory('${temp.path}/pubspec.yaml').createSync();
    final plan = await plugin.plan(
      GenerationContext.create(fileSystem: DefaultFileSystem(root: temp.path)),
    );
    final test = plan.operations.singleWhere(
      (operation) =>
          operation.path == 'test/domain/entities/user/user_test.dart',
    );
    expect(test.content, contains("import 'package:test/test.dart';"));
    expect(
      test.content,
      isNot(contains("import 'package:flutter_test/flutter_test.dart';")),
    );
  });

  group('versioned entity (issue #525)', () {
    test('emits schemaVersion and migrateWireName on @ZorphyEntity and '
        'imports the named upcaster', () async {
      final fileSystem = InMemoryFileSystem()
        ..seed('pubspec.yaml', 'name: browser_core\n');
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Profile',
            principalKey: ['profileId'],
            fields: const [PatternField(name: 'profileId', type: 'String')],
            schemaVersion: 2,
            migrateWireName: 'migrateProfile',
          ),
        ],
      );
      final content = (await plugin.plan(
        GenerationContext.create(fileSystem: fileSystem),
      )).operations.first.content!;
      expect(content, contains('@ZorphyEntity('));
      expect(content, contains('principalKey: #profileId,'));
      expect(content, contains('schemaVersion: 2,'));
      expect(content, contains('migrateWireName: #migrateProfile,'));
      expect(
        content,
        contains(
          "import 'package:browser_core/migrations/profile_migrate.dart';",
        ),
      );
    });

    test(
      'imports the upcaster relatively when the package name is unknown',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'Profile',
              principalKey: ['profileId'],
              fields: const [PatternField(name: 'profileId', type: 'String')],
              schemaVersion: 2,
              migrateWireName: 'migrateProfile',
            ),
          ],
        );
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        expect(
          content,
          contains("import '../../../../migrations/profile_migrate.dart';"),
        );
      },
    );

    test(
      'omits the versioning arguments when the spec declares none',
      () async {
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        expect(content, contains('@ZorphyEntity(principalKey: #id)'));
        expect(content, isNot(contains('schemaVersion')));
        expect(content, isNot(contains('migrateWireName')));
      },
    );

    test(
      'never emits the entity-only versioning arguments on a value',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'Money',
              archetype: ZorphyArchetype.value,
              fields: const [PatternField(name: 'cents', type: 'int')],
              schemaVersion: 2,
              migrateWireName: 'migrateMoney',
            ),
          ],
        );
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        expect(content, isNot(contains('schemaVersion')));
        expect(content, isNot(contains('migrateWireName')));
        // The upcaster import follows the annotation: a non-entity archetype
        // never references it (#525).
        expect(content, isNot(contains('migrations/money_migrate.dart')));
      },
    );
  });

  group('referenced field types (issue #498)', () {
    test('emits the explicit import list a spec supplies, after the '
        'annotation import and without duplicates', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [
              PatternField(name: 'state', type: 'NavigationState'),
            ],
            imports: const [
              'package:zorphy_annotation/zorphy_annotation.dart',
              '../navigation_state/navigation_state.dart',
            ],
          ),
        ],
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      // `orderDirectives` sorts the import block, so pin membership: the
      // annotation import the emitter always adds is not duplicated, and the
      // explicit URI is present exactly once.
      expect(
        content.split('\n').where((line) => line.startsWith('import ')),
        unorderedEquals([
          "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          "import '../navigation_state/navigation_state.dart';",
        ]),
      );
    });

    test(
      'resolves a sibling entity type to its library and imports it',
      () async {
        final project = Directory.systemTemp.createTempSync(
          'zcg_entity_types_',
        );
        addTearDown(() => project.deleteSync(recursive: true));
        _write(project, 'pubspec.yaml', 'name: shop_app\n');
        _write(
          project,
          '.dart_tool/package_config.json',
          jsonEncode({
            'configVersion': 2,
            'packages': [
              {
                'name': 'shop_app',
                'rootUri': '../',
                'packageUri': 'lib/',
                'languageVersion': '3.9',
              },
            ],
          }),
        );
        _write(
          project,
          'lib/src/domain/entities/navigation_state/navigation_state.dart',
          'final class NavigationState {}\n',
        );

        final plugin = EntityPlugin(
          root: project.path,
          entities: [
            EntitySpec(
              name: 'ImportProbe',
              archetype: ZorphyArchetype.value,
              fields: const [
                PatternField(name: 'state', type: 'NavigationState?'),
                PatternField(name: 'history', type: 'List<NavigationState>'),
                PatternField(name: 'id', type: 'String'),
              ],
            ),
          ],
        );
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        // One import for the sibling library even though two fields name it,
        // and the unresolved SDK type (`String`) imports nothing.
        expect(
          content.split('\n').where((line) => line.startsWith('import ')),
          unorderedEquals([
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
            "import 'package:shop_app/src/domain/entities/navigation_state/"
                "navigation_state.dart';",
          ]),
        );
      },
    );

    test(
      'fails loudly when a referenced type is declared by two libraries',
      () async {
        final project = Directory.systemTemp.createTempSync('zcg_entity_amb_');
        addTearDown(() => project.deleteSync(recursive: true));
        _write(project, 'pubspec.yaml', 'name: shop_app\n');
        _write(
          project,
          '.dart_tool/package_config.json',
          jsonEncode({
            'configVersion': 2,
            'packages': [
              {
                'name': 'shop_app',
                'rootUri': '../',
                'packageUri': 'lib/',
                'languageVersion': '3.9',
              },
            ],
          }),
        );
        _write(project, 'lib/src/a/state.dart', 'final class NavState {}\n');
        _write(project, 'lib/src/b/state.dart', 'final class NavState {}\n');

        final plugin = EntityPlugin(
          root: project.path,
          entities: [
            EntitySpec(
              name: 'ImportProbe',
              archetype: ZorphyArchetype.value,
              fields: const [PatternField(name: 'state', type: 'NavState')],
            ),
          ],
        );
        await expectLater(
          plugin.plan(context()),
          throwsA(
            isA<ZfaMisuseError>().having(
              (error) => error.message,
              'message',
              allOf(
                contains('NavState'),
                contains('package:shop_app/src/a/state.dart'),
              ),
            ),
          ),
        );
      },
    );

    test('picks the declaration an explicit package URI selects', () async {
      final project = Directory.systemTemp.createTempSync('zcg_entity_pick_');
      addTearDown(() => project.deleteSync(recursive: true));
      _seedPackage(project);
      _write(project, 'lib/src/a/state.dart', 'final class NavState {}\n');
      _write(project, 'lib/src/b/state.dart', 'final class NavState {}\n');

      final plugin = EntityPlugin(
        root: project.path,
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'state', type: 'NavState')],
            imports: const ['package:shop_app/src/b/state.dart'],
          ),
        ],
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      final imports = content
          .split('\n')
          .where((line) => line.startsWith('import '));
      expect(imports, contains("import 'package:shop_app/src/b/state.dart';"));
      expect(
        imports,
        isNot(contains("import 'package:shop_app/src/a/state.dart';")),
      );
    });

    test('a relative explicit import selects the same library as its '
        'package URI, without emitting both', () async {
      final project = Directory.systemTemp.createTempSync('zcg_entity_rel_');
      addTearDown(() => project.deleteSync(recursive: true));
      _seedPackage(project);
      _write(
        project,
        'lib/src/domain/entities/a/nav_state.dart',
        'final class NavState {}\n',
      );
      _write(
        project,
        'lib/src/domain/entities/b/nav_state.dart',
        'final class NavState {}\n',
      );

      // The entity is emitted at
      // lib/src/domain/entities/import_probe/import_probe.dart, so the
      // relative import names the sibling `a` library next to it.
      final plugin = EntityPlugin(
        root: project.path,
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'state', type: 'NavState')],
            imports: const ['../a/nav_state.dart'],
          ),
        ],
      );
      final content = (await plugin.plan(contextAt(project.path)))
          .operations
          .first
          .content!;
      expect(
        content.split('\n').where((line) => line.startsWith('import ')),
        unorderedEquals([
          "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          "import '../a/nav_state.dart';",
        ]),
      );
    });

    test('does not import the library it is emitting into itself', () async {
      final project = Directory.systemTemp.createTempSync('zcg_entity_own_');
      addTearDown(() => project.deleteSync(recursive: true));
      _seedPackage(project);
      // A type declared by the very file the entity is emitted to: importing
      // it would be a library importing itself.
      _write(
        project,
        'lib/src/domain/entities/import_probe/import_probe.dart',
        'final class SelfDeclared {}\n',
      );

      final plugin = EntityPlugin(
        root: project.path,
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'state', type: 'SelfDeclared')],
          ),
        ],
      );
      final content = (await plugin.plan(contextAt(project.path)))
          .operations
          .first
          .content!;
      expect(
        content.split('\n').where((line) => line.startsWith('import ')),
        unorderedEquals([
          "import 'package:zorphy_annotation/zorphy_annotation.dart';",
        ]),
      );
    });

    test('reports a referenced type no library declares as a diagnostic, '
        'pointing at the imports escape hatch', () async {
      final project = Directory.systemTemp.createTempSync('zcg_entity_miss_');
      addTearDown(() => project.deleteSync(recursive: true));
      _seedPackage(project);

      final plugin = EntityPlugin(
        root: project.path,
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [PatternField(name: 'state', type: 'RemoteState')],
          ),
        ],
      );
      final plan = await plugin.plan(context());
      expect(
        plan.diagnostics.single,
        allOf(contains('RemoteState'), contains('"imports"')),
      );
    });

    test('reports no diagnostic when every referenced type is a dart:core '
        'name', () async {
      final project = Directory.systemTemp.createTempSync('zcg_entity_core_');
      addTearDown(() => project.deleteSync(recursive: true));
      _seedPackage(project);

      final plugin = EntityPlugin(
        root: project.path,
        entities: [
          EntitySpec(
            name: 'ImportProbe',
            archetype: ZorphyArchetype.value,
            fields: const [
              PatternField(name: 'name', type: 'String'),
              PatternField(name: 'tags', type: 'List<String>'),
              PatternField(name: 'at', type: 'DateTime'),
            ],
          ),
        ],
      );
      final plan = await plugin.plan(context());
      expect(plan.diagnostics, isEmpty);
    });
  });

  group('composite principal key (issue #537)', () {
    test(
      'emits the zorphy list form for an identity spanning fields',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'CookieRecord',
              principalKey: const ['profileId', 'domain', 'path', 'name'],
              fields: const [
                PatternField(name: 'profileId', type: 'String'),
                PatternField(name: 'domain', type: 'String'),
                PatternField(name: 'path', type: 'String'),
                PatternField(name: 'name', type: 'String'),
              ],
            ),
          ],
        );
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        expect(
          content,
          contains(
            '@ZorphyEntity(principalKey: [#profileId, #domain, #path, #name])',
          ),
        );
      },
    );
  });

  group('@ZorphyMock field hints (issue #616)', () {
    test(
      'annotates only the seeded getters, with preset and example',
      () async {
        final plugin = EntityPlugin(
          entities: [
            EntitySpec(
              name: 'Profile',
              principalKey: ['id'],
              fields: const [
                PatternField(name: 'id', type: 'String'),
                PatternField(name: 'email', type: 'String'),
                PatternField(name: 'tags', type: 'List<String>'),
                PatternField(name: 'nickname', type: 'String?'),
              ],
              mockSeeds: const {
                'email': MockSeed(preset: 'email'),
                'tags': MockSeed(example: ['seed-a'], hasExample: true),
                'nickname': MockSeed(example: null, hasExample: true),
              },
            ),
          ],
        );
        final content = (await plugin.plan(context()))
            .operations
            .first
            .content!;
        expect(
          content,
          contains("@ZorphyMock(preset: 'email')\n  String get email;"),
        );
        expect(
          content,
          contains(
            "@ZorphyMock(example: [r'seed-a'])\n  List<String> get tags;",
          ),
        );
        expect(
          content,
          contains('@ZorphyMock(example: null)\n  String? get nickname;'),
        );
        // A field without a hint keeps a bare getter.
        expect(content, contains('@ZorphyEntity(principalKey: #id)'));
        expect(content, contains('String get id;'));
        expect(
          content,
          isNot(contains("@ZorphyMock(preset: 'email')\n  String get id;")),
        );
      },
    );

    test('escapes example strings so they stay literals', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Profile',
            principalKey: ['id'],
            fields: const [
              PatternField(name: 'id', type: 'String'),
              PatternField(name: 'price', type: 'String'),
              PatternField(name: 'path', type: 'String'),
            ],
            mockSeeds: const {
              'price': MockSeed(example: r'cost $5', hasExample: true),
              'path': MockSeed(example: r'C:\tmp', hasExample: true),
            },
          ),
        ],
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      // `$` must not become interpolation and `\` must not become an escape.
      expect(content, contains(r"@ZorphyMock(example: r'cost $5')"));
      expect(content, contains(r"@ZorphyMock(example: r'C:\tmp')"));
    });

    test('never annotates an intent getter', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Profile',
            principalKey: ['id'],
            fields: const [PatternField(name: 'id', type: 'String')],
            intents: const [
              IntentSpec(
                name: 'CreateProfile',
                fields: [PatternField(name: 'email', type: 'String')],
              ),
            ],
            mockSeeds: const {'id': MockSeed(preset: 'uuid')},
          ),
        ],
      );
      final content = (await plugin.plan(context())).operations.first.content!;
      expect(
        content,
        contains("@ZorphyMock(preset: 'uuid')\n  String get id;"),
      );
      expect(content, contains('String get email;'));
      expect(
        content,
        isNot(contains("@ZorphyMock(preset: 'uuid')\n  String get email;")),
      );
    });
  });
  group('EntityPlugin — zorphy_annotation gate (issue #1988)', () {
    test('drops the annotation import when the locked core re-exports it '
        '(dev.68)', () async {
      final root = Directory.systemTemp.createTempSync('zcg_entity_gate_');
      addTearDown(() => root.deleteSync(recursive: true));
      _write(root, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        root,
        'pubspec.lock',
        'packages:\n'
            '  zuraffa_core:\n'
            '    dependency: "direct main"\n'
            '    version: "8.0.0-dev.68"\n'
            'version: 1\n',
      );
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
      final content = (await plugin.plan(contextAt(root.path)))
          .operations
          .first
          .content!;
      expect(
        content,
        isNot(contains('package:zorphy_annotation/zorphy_annotation.dart')),
      );
    });

    test('keeps the annotation import below the reexport (dev.67)', () async {
      final root = Directory.systemTemp.createTempSync('zcg_entity_gate_');
      addTearDown(() => root.deleteSync(recursive: true));
      _write(root, 'pubspec.yaml', 'name: shop_app\n');
      _write(
        root,
        'pubspec.lock',
        'packages:\n'
            '  zuraffa_core:\n'
            '    dependency: "direct main"\n'
            '    version: "8.0.0-dev.67"\n'
            'version: 1\n',
      );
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
      final content = (await plugin.plan(contextAt(root.path)))
          .operations
          .first
          .content!;
      expect(
        content,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
    });
  });

  group('an empty principalKey is a misuse, not a crash (issue #2164)', () {
    test('plan throws ZfaMisuseError for principalKey: const []', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Broken',
            principalKey: const [],
            fields: const [PatternField(name: 'id', type: 'String')],
          ),
        ],
      );
      await expectLater(plugin.plan(context()), throwsA(isA<ZfaMisuseError>()));
    });
  });
}

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

/// Writes the minimal consumer package (`pubspec.yaml` + package config) the
/// analyzer-backed type resolution needs, with [name] as the root package.
void _seedPackage(Directory root, {String name = 'shop_app'}) {
  _write(root, 'pubspec.yaml', 'name: $name\n');
  _write(
    root,
    '.dart_tool/package_config.json',
    jsonEncode({
      'configVersion': 2,
      'packages': [
        {
          'name': name,
          'rootUri': '../',
          'packageUri': 'lib/',
          'languageVersion': '3.9',
        },
      ],
    }),
  );
}
