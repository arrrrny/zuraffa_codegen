import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';

void main() {
  // A v3 entity with its generated `<Entity>Fields` constants — no legacy
  // v2 `.zorphy.dart` file is involved.
  const entitySource = '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
  String get name;
  int get age;
}

abstract final class UserFields {
  static const ZorphyField<User, String> id = ZorphyField<User, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: '/id',
    get: (u) => u.id,
    set: (u, v) => u.copyWith(id: v),
  );
  static const ZorphyField<User, String> name = ZorphyField<User, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: '/name',
    get: (u) => u.name,
    set: (u, v) => u.copyWith(name: v),
  );
  static const ZorphyField<User, int> age = ZorphyField<User, int>(
    name: 'age',
    jsonKey: 'age',
    pointer: '/age',
    get: (u) => u.age,
    set: (u, v) => u.copyWith(age: v),
  );
}
''';

  const intentSource = '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

@ZorphyIntent(replaySafe: true)
abstract class \$DeleteUser {
  String get id;
}
''';

  const unionSource = '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

@ZorphyUnion(discriminator: 'type')
abstract class \$Shape {
  double get area;
}
''';

  group('EntityFieldResolver — archetype detection', () {
    test('resolves a @ZorphyEntity with its principal key', () {
      final info = EntityFieldResolver.resolve(entitySource);
      expect(info, isNotNull);
      expect(info!.entityName, 'User');
      expect(info.archetype, ZorphyArchetype.entity);
      expect(info.principalKey, 'id');
      expect(info.discriminator, 'kind');
    });

    test('resolves a @ZorphyIntent with its replay-safety flag', () {
      final info = EntityFieldResolver.resolve(intentSource);
      expect(info, isNotNull);
      expect(info!.entityName, 'DeleteUser');
      expect(info.archetype, ZorphyArchetype.intent);
      expect(info.replaySafe, isTrue);
    });

    test('resolves a @ZorphyUnion with a custom discriminator', () {
      final info = EntityFieldResolver.resolve(unionSource);
      expect(info, isNotNull);
      expect(info!.archetype, ZorphyArchetype.union);
      expect(info.discriminator, 'type');
    });

    test('returns null when no archetype annotation is present', () {
      expect(EntityFieldResolver.resolve('class Plain {}'), isNull);
    });
  });

  group('EntityFieldResolver — <Entity>Fields introspection', () {
    test('reads ZorphyField<T, V> constants with name and value type', () {
      final info = EntityFieldResolver.resolve(entitySource)!;
      expect(info.fields.map((f) => f.name), ['id', 'name', 'age']);
      expect(info.fields.map((f) => f.valueType), ['String', 'String', 'int']);
      expect(info.fields.first.pointer, '/id');
    });

    test('fieldByPointer resolves a field by its JSON pointer', () {
      final info = EntityFieldResolver.resolve(entitySource)!;
      expect(info.fieldByPointer('/name')?.name, 'name');
      expect(info.fieldByPointer('/missing'), isNull);
    });

    test('resolveAll finds every archetype in a multi-declaration library', () {
      final all = EntityFieldResolver.resolveAll(
        '$entitySource\n$intentSource\n$unionSource',
      );
      expect(
        all.map((e) => e.entityName),
        containsAll(['User', 'DeleteUser', 'Shape']),
      );
      expect(all.length, 3);
    });
  });
}
