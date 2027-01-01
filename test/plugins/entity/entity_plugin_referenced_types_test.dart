import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

void _write(Directory dir, String rel, String content) {
  final file = File(p.join(dir.path, rel));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

void main() {
  late Directory app;

  setUp(() {
    app = Directory.systemTemp.createTempSync('zfa_entity_typeref_');
    _write(app, 'pubspec.yaml', 'name: demo_app\n');
    _write(
      app,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'demo_app', 'rootUri': '../', 'packageUri': 'lib/'},
        ],
      }),
    );
    _write(
      app,
      'lib/src/domain/entities/archetype/archetype.dart',
      'abstract class \$Archetype {}\n',
    );
  });

  tearDown(() {
    if (app.existsSync()) app.deleteSync(recursive: true);
  });

  test(
    'an entity field referencing a \$Entity archetype gets its import — the '
    'reported defect: the old regex dropped the leading \$ and emitted no '
    'import, so the generated library referenced an undefined \$Archetype',
    () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Thing',
            principalKey: ['id'],
            fields: const [
              PatternField(name: 'id', type: 'String'),
              PatternField(name: 'ref', type: '\$Archetype'),
            ],
          ),
        ],
        root: app.path,
      );
      final plan = await plugin.plan(GenerationContext.create(root: app.path));
      final library = plan.operations
          .firstWhere(
            (op) => op.path == 'lib/src/domain/entities/thing/thing.dart',
          )
          .content!;
      expect(
        library,
        contains(
          "import 'package:demo_app/src/domain/entities/archetype/archetype.dart';",
        ),
      );
    },
  );

  test('an entity field referencing a _Private type gets its import — the old '
      'regex dropped the leading _', () async {
    _write(
      app,
      'lib/src/domain/entities/helper/helper.dart',
      'class _Helper {}\n',
    );
    final plugin = EntityPlugin(
      entities: [
        EntitySpec(
          name: 'Thing',
          principalKey: ['id'],
          fields: const [
            PatternField(name: 'id', type: 'String'),
            PatternField(name: 'helper', type: '_Helper'),
          ],
        ),
      ],
      root: app.path,
    );
    final plan = await plugin.plan(GenerationContext.create(root: app.path));
    final library = plan.operations
        .firstWhere(
          (op) => op.path == 'lib/src/domain/entities/thing/thing.dart',
        )
        .content!;
    expect(
      library,
      contains(
        "import 'package:demo_app/src/domain/entities/helper/helper.dart';",
      ),
    );
  });
}
