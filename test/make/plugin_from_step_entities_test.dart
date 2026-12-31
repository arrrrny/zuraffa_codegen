import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/cli/zfa_command.dart'
    show CliUsageException;
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';
import 'package:zuraffa_codegen/src/plugins/entity/entity_plugin.dart';

import '../support/consumer_package.dart';

/// Pairing test for the entity spec parsing (AGENTS.md rule 11): the entity
/// fields a step can carry, and the root the plugin resolves against.
void main() {
  test('a step carries the entity imports list and the project root', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'ImportProbe',
        spec: const {
          'archetype': 'value',
          'fields': {'state': 'NavigationState'},
          'imports': ['../navigation_state/navigation_state.dart'],
        },
      ),
      root: '/tmp/shop_app',
    ) as EntityPlugin;

    expect(plugin.root, '/tmp/shop_app');
    expect(plugin.entities.single.imports, [
      '../navigation_state/navigation_state.dart',
    ]);
  });

  test('schemaVersion and migrateWireName reach the entity spec', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'Profile',
        spec: const {
          'fields': {'id': 'String'},
          'schemaVersion': 2,
          'migrateWireName': 'ProfileV1',
        },
      ),
    ) as EntityPlugin;

    expect(plugin.entities.single.schemaVersion, 2);
    expect(plugin.entities.single.migrateWireName, 'ProfileV1');
  });

  test('a composite principal key is a list of field names', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'Listing',
        spec: const {
          'fields': {'sellerId': 'String', 'sku': 'String'},
          'principalKey': ['sellerId', 'sku'],
        },
      ),
    ) as EntityPlugin;

    expect(plugin.entities.single.principalKey, ['sellerId', 'sku']);
  });

  test('a malformed imports list is refused', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'ImportProbe',
          spec: const {'imports': 'not-a-list'},
        ),
      ),
      throwsA(anything),
    );
  });

  // --- issue #2172: _outputPath routes through _relativePath, so an entity
  // path that escapes the package is a usage error, not an emitted traversal.
  test('an entity path that escapes the package is a usage error', () {
    expect(
      () => pluginFromStep(
        MakeStep(
          plugin: 'entity',
          target: 'Product',
          spec: const {
            'fields': {'id': 'String'},
            'path': '../../outside.dart',
          },
        ),
      ),
      throwsA(isA<CliUsageException>()),
      reason: 'an entity path must stay package-relative',
    );
  });

  test('an entity path inside the package is accepted', () {
    final plugin = pluginFromStep(
      MakeStep(
        plugin: 'entity',
        target: 'Product',
        spec: const {
          'fields': {'id': 'String'},
          'path': 'lib/src/models/product.dart',
        },
      ),
    ) as EntityPlugin;
    expect(plugin.entities.single.path, 'lib/src/models/product.dart');
  });

  /// --- issue #2215: declaredEntityPayload ---
  ///
  /// (a) it must not fall back to an unrelated entity in the same file when the
  /// target is not among the resolved entities (`orElse: () => resolved.first`);
  /// (b) its spec-field fallback must read non-static `FieldDeclaration`s, not
  /// just getters (the fields the emitted paired test pins).

  /// A resolvable consumer fixture: [files] under `lib/`, plus the package config
  /// the resolver needs (seedConsumerPackage writes it).
  Directory declaredPayloadFixture(Map<String, String> files) {
    final temp = Directory.systemTemp.createTempSync('zfa_declared_payload_');
    addTearDown(() => temp.deleteSync(recursive: true));
    seedConsumerPackage(temp, types: const []);
    files.forEach((path, contents) {
      File(p.join(temp.path, path))
        ..createSync(recursive: true)
        ..writeAsStringSync(contents);
    });
    return temp;
  }

  /// Two entities in one file, each with a distinct principal key, no generated
  /// `<Entity>Fields` part, so the spec getters are the only field surface.
  const twoEntityLibrary = '''
part 'entities.zorphy.dart';

@ZorphyEntity(principalKey: #aId)
abstract class \$Alpha {
  String get aId;
  String get alphaName;
}

@ZorphyEntity(principalKey: #bId)
abstract class \$Beta {
  String get bId;
  String get betaName;
}
''';

  const twoEntityPart = '''
part of 'entities.dart';

final class Alpha {}

final class Beta {}
''';

  test('declaredEntityPayload returns {} when the target is not in the file '
      '(issue #2215: the orElse resolved.first leaks an unrelated entity)', () {
    final temp = declaredPayloadFixture({
      'lib/src/entities.dart': twoEntityLibrary,
      'lib/src/entities.zorphy.dart': twoEntityPart,
    });

    final payload = declaredEntityPayload(
      temp.path,
      'package:consumer_app/src/entities.dart',
      'Ghost',
    );

    expect(
      payload,
      isEmpty,
      reason:
          'no entity named Ghost is declared; falling back to the first '
          'entity in the file would pin Alpha\'s principal key and fields on '
          'Ghost, and the paired test would reference fields Ghost never '
          'declared',
    );
  });

  test('declaredEntityPayload still returns the matching entity when it is present', () {
    final temp = declaredPayloadFixture({
      'lib/src/entities.dart': twoEntityLibrary,
      'lib/src/entities.zorphy.dart': twoEntityPart,
    });

    final payload = declaredEntityPayload(
      temp.path,
      'package:consumer_app/src/entities.dart',
      'Beta',
    );

    // Negative control for the fix above: the happy path is unchanged.
    expect(payload['principalKey'], 'bId');
    expect(payload['fields'], containsPair('bId', 'String'));
    expect(payload['fields'], containsPair('betaName', 'String'));
    expect(payload['fields'], isNot(contains('aId')));
  });

  test(
    'declaredEntityPayload reads non-static FieldDeclarations on the spec class '
    '(issue #2215: _specGetterFields ignored them) and skips static fields',
    () {
      final temp = declaredPayloadFixture({
        'lib/src/order.dart': '''
part 'order.zorphy.dart';

@ZorphyEntity(principalKey: #sku)
abstract class \$Order {
  String sku;
  int qty;
  static const String helper = 'not a field';
}
''',
        'lib/src/order.zorphy.dart': '''
part of 'order.dart';

final class Order {}
''',
      });

      final payload = declaredEntityPayload(
        temp.path,
        'package:consumer_app/src/order.dart',
        'Order',
      );

      expect(payload['principalKey'], 'sku');
      final fields = payload['fields'];
      expect(
        fields,
        isNotNull,
        reason:
            'the spec class declares non-static fields; the payload must '
            'carry them so the paired test pins them',
      );
      final fieldsMap = fields! as Map<String, String>;
      expect(fieldsMap, containsPair('sku', 'String'));
      expect(fieldsMap, containsPair('qty', 'int'));
      expect(
        fieldsMap,
        isNot(contains('helper')),
        reason: 'a static field is not part of the instance surface',
      );
    },
  );
}
