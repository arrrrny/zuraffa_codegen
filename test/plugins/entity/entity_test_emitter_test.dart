import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_test_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/entity/intent_test_emitter.dart';

void main() {
  const emitter = EntityTestEmitter();

  String emit({
    String entityPath = 'lib/src/domain/entities/user/user.dart',
    List<EntityTestTarget> entities = const [
      EntityTestTarget(
        name: 'User',
        principalKey: ['id'],
        fields: [
          PatternField(name: 'id', type: 'String'),
          PatternField(name: 'name', type: 'String'),
        ],
      ),
    ],
    List<IntentTestTarget> intents = const [],
    String? packageName,
    bool flutter = false,
  }) => CodeBuilderFactory.emit(
    emitter.emitLibrary(
      entityPath: entityPath,
      entities: entities,
      intents: intents,
      packageName: packageName,
      flutter: flutter,
    ),
  );

  group('testPathFor', () {
    test('pairs lib/src with test (AGENTS.md rule 11)', () {
      expect(
        emitter.testPathFor('lib/src/domain/entities/user/user.dart'),
        'test/domain/entities/user/user_test.dart',
      );
    });

    test('strips a bare lib/ prefix', () {
      expect(
        emitter.testPathFor('lib/ast/ui_node.dart'),
        'test/ast/ui_node_test.dart',
      );
    });

    test('keeps a path that is not under lib', () {
      expect(
        emitter.testPathFor('domain/user.dart'),
        'test/domain/user_test.dart',
      );
    });
  });

  group('emitLibrary', () {
    test('imports the entity by package when the package name is known', () {
      final content = emit(packageName: 'browser_core');
      expect(
        content,
        contains(
          "import 'package:browser_core/src/domain/entities/user/user.dart';",
        ),
      );
      expect(content, contains("import 'package:test/test.dart';"));
    });

    test('imports the entity relatively when the package name is unknown', () {
      final content = emit();
      expect(
        content,
        contains(
          "import '../../../../lib/src/domain/entities/user/user.dart';",
        ),
      );
    });

    test('imports flutter_test instead of test in a Flutter package '
        '(issue #495)', () {
      final content = emit(packageName: 'browser_core', flutter: true);
      expect(
        content,
        contains("import 'package:flutter_test/flutter_test.dart';"),
      );
      expect(content, isNot(contains("import 'package:test/test.dart';")));
    });

    test('appends the intent boundary groups declared in the same library '
        '(issue #633)', () {
      final content = emit(
        intents: const [
          IntentTestTarget(
            name: 'Ping',
            root: 'Ping',
            discriminator: 'kind',
            replaySafe: true,
          ),
        ],
      );
      expect(content, contains("group('User'"));
      expect(content, contains("group('Ping'"));
      expect(content, contains('Ping.fromWire(intent.toWire())'));
    });

    test('keeps package:test in a pure Dart package', () {
      final content = emit(packageName: 'browser_core');
      expect(content, contains("import 'package:test/test.dart';"));
      expect(content, isNot(contains('package:flutter_test')));
    });

    test('keeps the relative import for a path outside lib even when the '
        'package name is known', () {
      final content = emit(
        entityPath: 'domain/user.dart',
        packageName: 'browser_core',
      );
      expect(content, contains("import '../../domain/user.dart';"));
      expect(content, isNot(contains('package:browser_core/')));
    });

    test('pins the principal key, patch, lens and wire surface', () {
      final content = emit();
      expect(content, contains("group('User'"));
      expect(content, contains('UserMockData.single()'));
      expect(content, contains('UserMockData.single(seed: 1)'));
      expect(
        content,
        contains('User.descriptor.principalKeyFields.single.name'),
      );
      expect(content, contains('User.descriptor.encodeKey(baseline)'));
      expect(content, contains('User.descriptor.validateKey(baseline).isOk'));
      expect(content, contains('User.descriptor.keyDigest(baseline)'));
      expect(
        content,
        contains('User.descriptor.keyComponent(baseline, \'id\')'),
      );
      expect(content, contains('UserPatch.diff(baseline, applied)'));
      expect(content, contains('UserPatch.fromWire('));
      expect(content, contains('User.lenses.name'));
      expect(content, contains('UserFields.name.pointer'));
      expect(content, contains("User.resolvePath('/name')"));
      expect(content, contains('User.fromWire(wire)'));
      expect(content, contains("wire.remove('id')"));
    });

    test('pins the schema version and the forward-version rejection for a '
        'versioned entity (issue #525)', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'Profile',
            principalKey: ['profileId'],
            fields: [PatternField(name: 'profileId', type: 'String')],
            schemaVersion: 2,
          ),
        ],
      );
      expect(content, contains('expect(Profile.descriptor.schemaVersion, 2);'));
      expect(content, contains("wire['schemaVersion'] = 3;"));
      expect(
        content,
        contains('expect(Profile.fromWire(wire).isOk, isFalse);'),
      );
    });

    test('pins the wired upcaster and decodes an older persisted version '
        '(issue #525)', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'Profile',
            principalKey: ['profileId'],
            fields: [PatternField(name: 'profileId', type: 'String')],
            schemaVersion: 2,
            migrateWireName: 'migrateProfile',
          ),
        ],
      );
      expect(
        content,
        contains('expect(Profile.descriptor.migrateWire, isNotNull);'),
      );
      expect(content, contains("wire['schemaVersion'] = 1;"));
      expect(content, contains('expect(Profile.fromWire(wire).isOk, isTrue);'));
    });

    test('emits no schema-version row for an unversioned entity', () {
      final content = emit();
      expect(content, isNot(contains('schemaVersion')));
    });

    test('omits the principal-key row for an entity that declares none', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'Money',
            fields: [PatternField(name: 'cents', type: 'int')],
          ),
        ],
      );
      expect(content, isNot(contains('principalKeyFields')));
      expect(content, isNot(contains('principalKey')));
    });

    test('omits the corrupt-wire row when every field is nullable', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'Note',
            principalKey: ['id'],
            fields: [
              PatternField(name: 'id', type: 'String?'),
              PatternField(name: 'body', type: 'String?'),
            ],
          ),
        ],
      );
      expect(content, isNot(contains('wire.remove')));
    });

    test('falls through to a required field when the principal key is '
        'nullable', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'Note',
            principalKey: ['id'],
            fields: [
              PatternField(name: 'id', type: 'String?'),
              PatternField(name: 'body', type: 'String'),
            ],
          ),
        ],
      );
      expect(content, contains("wire.remove('body')"));
    });

    test('pins every component of a composite principal key (issue #537)', () {
      final content = emit(
        entities: const [
          EntityTestTarget(
            name: 'CookieRecord',
            principalKey: ['profileId', 'domain'],
            fields: [
              PatternField(name: 'profileId', type: 'String'),
              PatternField(name: 'domain', type: 'String'),
            ],
          ),
        ],
      );
      expect(content, isNot(contains('principalKeyFields.single')));
      expect(content, contains('principalKeyFields.length'));
      expect(content, contains("'profileId': baseline.profileId"));
      expect(content, contains("'domain': baseline.domain"));
    });

    test('pins the whole lens result against copyWith', () {
      final content = emit();
      expect(content, contains('baseline.copyWith(name: other.name)'));
    });

    test('one group per entity, in declaration order', () {
      final content = emit(
        entities: const [
          EntityTestTarget(name: 'User', principalKey: ['id']),
          EntityTestTarget(name: 'Post', principalKey: ['id']),
        ],
      );
      expect(content, contains("group('User'"));
      expect(content, contains("group('Post'"));
      expect(
        content.indexOf("group('User'"),
        lessThan(content.indexOf("group('Post'")),
      );
    });

    test('emission is deterministic', () {
      expect(emit(), emit());
    });

    test('escapes a dollar sign in a principal-key name (issue #2149)', () {
      // Principal-key names reach literalString (lines 180/213) as string
      // literals. Real names are identifiers, but the emitter must escape any
      // dynamic name it interpolates into a literal, so a `$` is emitted
      // escaped (defense-in-depth for a non-identifier spec name).
      const key =
          'id'
          r'$x'; // id$x
      final content = emit(
        entities: [
          EntityTestTarget(
            name: 'User',
            principalKey: [key],
            fields: [PatternField(name: 'id', type: 'String')],
          ),
        ],
      );
      expect(content, contains(r"'id\$x'"));
    });
  });
}
