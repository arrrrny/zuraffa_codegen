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

    expect(code, contains(r"_$class('class')"));
    expect(code, contains(r"_$try('try')"));
  });

  test('members that collide after camel-casing are disambiguated', () {
    final code = emit(
      const GraphQLEnumType(name: 'Odd', values: ['SOME_VALUE', 'SomeValue']),
    );

    expect(code, contains("someValue('SOME_VALUE')"));
    expect(code, contains("someValue\$2('SomeValue')"));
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
}
