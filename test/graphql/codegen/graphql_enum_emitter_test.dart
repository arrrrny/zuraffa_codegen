import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_enum_emitter.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

String emit(GraphQLEnumType type) =>
    GraphqlEnumEmitter().emit(type).accept(DartEmitter()).toString();

void main() {
  test('emits a Dart enum carrying each GraphQL wire value', () {
    final code = emit(
      const GraphQLEnumType(
        name: 'CurrencyCode',
        values: ['USD', 'TRY', 'EUR'],
      ),
    );

    expect(code, contains('enum CurrencyCode {'));
    expect(code, contains("USD('USD')"));
    expect(code, contains("TRY('TRY')"));
    expect(code, contains("EUR('EUR')"));
    expect(code, contains('final String wire;'));
    expect(code, contains('const CurrencyCode(this.wire);'));
  });

  test('a member that is a Dart keyword is escaped, not dropped', () {
    final code = emit(
      const GraphQLEnumType(name: 'OrderType', values: ['class', 'try']),
    );

    expect(code, contains(r"class$('class')"));
    expect(code, contains(r"try$('try')"));
  });

  test('members that collide after sanitizing are disambiguated', () {
    final code = emit(
      const GraphQLEnumType(name: 'Odd', values: ['foo-bar', 'foo.bar']),
    );

    expect(code, contains("fooBar('foo-bar')"));
    expect(code, contains("fooBar\$2('foo.bar')"));
  });

  test('decodes from the wire through a strict fromWire', () {
    final code = emit(
      const GraphQLEnumType(name: 'SortOrder', values: ['ASC', 'DESC']),
    );

    expect(code, contains('static const Map<String, SortOrder> _byWire'));
    expect(code, contains("'ASC': SortOrder.ASC"));
    expect(code, contains('static SortOrder fromWire(String wire)'));
    expect(code, contains('Unknown SortOrder'));
    expect(code, contains('String toWire()'));
  });

  test('output is deterministic for the same enum', () {
    const type = GraphQLEnumType(name: 'SortOrder', values: ['ASC', 'DESC']);
    expect(emit(type), emit(type));
  });

  test('members colliding with the emitter own members are escaped', () {
    final code = emit(
      const GraphQLEnumType(
        name: 'Wirey',
        values: ['wire', 'fromWire', 'toWire'],
      ),
    );
    // These collide with the enum's own `wire` field and `fromWire` /
    // `toWire` methods, so the constants must be escaped, not emitted raw.
    expect(code, contains(r"wire$('wire')"));
    expect(code, contains(r"fromWire$('fromWire')"));
    expect(code, contains(r"toWire$('toWire')"));
  });

  test(
    'members colliding with implicit Enum members and leading _ are escaped',
    () {
      final code = emit(
        const GraphQLEnumType(
          name: 'Implicit',
          values: ['values', 'index', '_private'],
        ),
      );
      expect(code, contains(r"values$('values')"));
      expect(code, contains(r"index$('index')"));
      expect(code, contains(r"private$('_private')"));
    },
  );

  test('ordinary wire tokens stay verbatim and keywords stay escaped', () {
    final code = emit(
      const GraphQLEnumType(name: 'Mixed', values: ['USD', 'class']),
    );
    expect(code, contains(r"USD('USD')"));
    expect(code, contains(r"class$('class')"));
  });
}
