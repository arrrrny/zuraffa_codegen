import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/durable_identity_wire.dart';

/// The one `_zfaIdentityWireValue` helper both durable use-case emitters
/// embed, so a `@ZorphyValue` / `Enum` identity never reaches
/// `zfaCanonicalJson` raw (zuraffa_codegen#1363).
void main() {
  group('identityWireValue', () {
    late String source;
    setUpAll(() {
      source = CodeBuilderFactory.emit(identityWireValue());
    });

    test('emits the private normalizer every identity entry calls', () {
      expect(source, contains('Object? _zfaIdentityWireValue(Object? value)'));
    });

    test('normalizes null, Enum and Zorphy wire values', () {
      expect(source, contains('null => null,'));
      expect(source, contains('final Enum enumValue => enumValue.name,'));
      expect(
        source,
        contains('final ZorphyWireEncodable encodable => encodable.toWire(),'),
      );
    });

    test('recurses into map values and iterable elements', () {
      expect(source, contains('final Map<Object?, Object?> map =>'));
      expect(source, contains('_zfaIdentityWireValue(entry.value)'));
      expect(source, contains('final Iterable<Object?> values =>'));
      expect(
        source,
        contains('_zfaIdentityWireValue(value)'),
        reason: 'an Iterable element is normalized like a top-level value',
      );
    });

    test('the Map arm precedes the Iterable arm', () {
      expect(
        source.indexOf('final Map<Object?, Object?> map'),
        lessThan(source.indexOf('final Iterable<Object?> values')),
      );
    });

    test('a JSON-native value falls through unchanged', () {
      expect(source, contains('final Object? other => other,'));
    });
  });
}
