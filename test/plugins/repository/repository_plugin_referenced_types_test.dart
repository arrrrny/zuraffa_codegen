import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/entity_key.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

void _write(Directory dir, String rel, String content) {
  final file = File(p.join(dir.path, rel));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

void main() {
  late Directory app;

  setUp(() {
    app = Directory.systemTemp.createTempSync('zfa_repo_typeref_');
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
    _write(app, 'lib/src/domain/entities/thing/thing.dart', 'class Thing {}\n');
  });

  tearDown(() {
    if (app.existsSync()) app.deleteSync(recursive: true);
  });

  test('a repository whose principal key is a \$Entity archetype imports it — '
      'the reported defect: the old regex dropped the leading \$ from the key '
      'type and emitted no key import', () async {
    final plugin = RepositoryPlugin(
      entities: const ['Thing'],
      key: EntityKey(type: '\$Archetype', components: const ['id']),
      root: app.path,
    );
    final plan = await plugin.plan(GenerationContext.create(root: app.path));
    final contract = plan.operations
        .firstWhere(
          (op) =>
              op.path == 'lib/src/domain/repositories/thing_repository.dart',
        )
        .content!;
    expect(
      contract,
      contains(
        "import 'package:demo_app/src/domain/entities/archetype/archetype.dart';",
      ),
    );
  });
}
