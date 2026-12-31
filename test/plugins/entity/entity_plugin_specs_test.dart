import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

GenerationContext _context() =>
    GenerationContext.create(fileSystem: InMemoryFileSystem());

void main() {
  group('EntityPluginSpecs', () {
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
        final content = (await plugin.plan(_context()))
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
        expect(
          content,
          isNot(contains("@ZorphyMock(preset: 'email')\n  String get id;")),
        );
      },
    );

    test('emits the archetype annotation over the principal key', () async {
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Order',
            principalKey: ['id'],
            fields: const [
              PatternField(name: 'id', type: 'String'),
              PatternField(name: 'total', type: 'int'),
            ],
          ),
        ],
      );
      final content = (await plugin.plan(_context())).operations.first.content!;

      expect(content, contains('@Zorphy'));
      expect(content, contains('String get id;'));
      expect(content, contains('int get total;'));
    });

    test('escapes a dollar sign and a backslash in a mock preset (issue #2149)', () async {
      // literalString(raw: false) on the preset (line 111) left `$` and `\`
      // unescaped in the emitted @ZorphyMock(preset: ...). The preset is a seed
      // NAME string, not a symbol, so it must be escaped.
      const preset =
          'pr'
          r'$ef\x'; // pr$ef\x
      final plugin = EntityPlugin(
        entities: [
          EntitySpec(
            name: 'Profile',
            fields: const [PatternField(name: 'handle', type: 'String')],
            mockSeeds: const {'handle': MockSeed(preset: preset)},
          ),
        ],
      );
      final content = (await plugin.plan(_context())).operations.first.content!;
      expect(content, contains(r"'pr\$ef\\x'"));
      expect(parseString(content: content).errors, isEmpty);
    });
  });
}
