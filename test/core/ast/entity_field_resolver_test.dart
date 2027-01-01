import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';

void main() {
  group('EntityFieldResolver.resolve', () {
    test('returns the first archetype when a library declares several', () {
      const source = '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

@ZorphyValue()
abstract class \$Money {
  int get cents;
}
''';
      final first = EntityFieldResolver.resolve(source);
      expect(first, isNotNull);
      expect(first!.entityName, 'User');
      expect(first.archetype, ZorphyArchetype.entity);

      final all = EntityFieldResolver.resolveAll(source);
      expect(all.map((e) => e.archetype), [
        ZorphyArchetype.entity,
        ZorphyArchetype.value,
      ]);
    });

    test('resolves a @ZorphyState archetype', () {
      const source = '''
@ZorphyState()
abstract class \$CounterState {
  int get count;
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.archetype, ZorphyArchetype.state);
      expect(info.entityName, 'CounterState');
    });

    test('a non-symbol principalKey resolves to null', () {
      const source = '''
@ZorphyEntity(principalKey: id)
abstract class \$User {
  String get id;
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.principalKey, isNull);
      expect(info.principalKeyComponents, isEmpty);
    });

    test('a composite principalKey keeps every component in order', () {
      const source = '''
@ZorphyEntity(principalKey: [#sellerId, #sku])
abstract class \$Listing {
  String get sellerId;
  String get sku;
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.principalKeyComponents, ['sellerId', 'sku']);
      expect(info.principalKey, 'sellerId');
    });

    test('an explicit replaySafe: false is reported as false', () {
      const source = '''
@ZorphyIntent(replaySafe: false)
abstract class \$CreateUser {
  String get name;
}
''';
      expect(EntityFieldResolver.resolve(source)!.replaySafe, isFalse);
    });

    test('a non-string discriminator falls back to kind', () {
      const source = '''
@ZorphyUnion(discriminator: 42)
abstract class \$Shape {
  double get area;
}
''';
      expect(EntityFieldResolver.resolve(source)!.discriminator, 'kind');
    });
  });

  group('EntityFieldResolver — <Entity>Fields details', () {
    test('a field without a pointer named argument defaults to /<name>', () {
      const source = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

abstract final class UserFields {
  static const ZorphyField<User, String> id =
      ZorphyField<User, String>(name: 'id');
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.fields.single.pointer, '/id');
    });

    test('only static fields are recovered as ZorphyField constants', () {
      const source = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

abstract final class UserFields {
  static const ZorphyField<User, String> id =
      ZorphyField<User, String>(name: 'id', pointer: '/id');
  final int notAConstant = 1;
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.fields.map((f) => f.name), ['id']);
    });

    test('a member with no recoverable value type is not a field', () {
      const source = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

abstract final class UserFields {
  static const bare = 1;
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.fields, isEmpty);
    });

    test('fieldByPointer is exact-match only', () {
      const source = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

abstract final class UserFields {
  static const ZorphyField<User, String> id =
      ZorphyField<User, String>(name: 'id', pointer: '/id');
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.fieldByPointer('/id')?.name, 'id');
      expect(info.fieldByPointer('/id/child'), isNull);
      expect(info.fieldByPointer('id'), isNull);
    });

    test('a MapEntry<String, int> in <Entity>Fields is not a field', () {
      const source = '''
@ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}

abstract final class UserFields {
  static const ZorphyField<User, String> id =
      ZorphyField<User, String>(name: 'id', pointer: '/id');
  static const pair = MapEntry<String, int>('a', 1);
}
''';
      final info = EntityFieldResolver.resolve(source)!;
      expect(info.fields.map((f) => f.name), ['id']);
      expect(info.fields.map((f) => f.valueType), ['String']);
    });
  });

  group('EntityFieldResolver — prefixed annotations', () {
    test('a prefixed @z.ZorphyEntity() resolves as an entity', () {
      const source = '''
import 'package:zorphy_annotation/zorphy_annotation.dart' as z;

@z.ZorphyEntity(principalKey: #id)
abstract class \$User {
  String get id;
}
''';
      final info = EntityFieldResolver.resolve(source);
      expect(info, isNotNull);
      expect(info!.archetype, ZorphyArchetype.entity);
      expect(info.entityName, 'User');
      expect(info.principalKey, 'id');
    });
  });
}
