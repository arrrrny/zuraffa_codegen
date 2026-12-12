import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

GenerationContext context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  final plugin = EntityPlugin(
    entities: [
      EntitySpec(
        name: 'User',
        principalKey: 'id',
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
          principalKey: 'id',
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

  test('an empty entity list plans no operations', () async {
    final plan = await EntityPlugin(entities: const []).plan(context());
    expect(plan.operations, isEmpty);
  });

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
}
