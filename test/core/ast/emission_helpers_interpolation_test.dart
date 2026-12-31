import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';

/// The exact current interpolated string literals (the byte-identity target),
/// copied from the CAS/sync_http emitters on master.
const _currentLiteral1 = r"'sync pull answered invalid JSON: $error'";
const _currentLiteral2 = r"'sync pull timed out after ${_timeout.inSeconds}s'";
const _currentLiteral3 =
    r"""'compareAndSet under "$key" built a ${_descriptor.typeName} keyed elsewhere'""";
const _currentLiteral4 =
    r"'compareAndSet failed: ${AppFailure.from(error, stackTrace).message}'";

void main() {
  group(
    'EmissionPatterns.interpolatedStringSource (string interpolation, #2501)',
    () {
      test('reproduces a simple identifier interpolation byte-for-byte', () {
        final s = EmissionPatterns.interpolatedStringSource("'", [
          'sync pull answered invalid JSON: ',
          refer('error'),
        ]);
        expect(s, _currentLiteral1);
      });

      test('reproduces a braced expression interpolation byte-for-byte', () {
        final s = EmissionPatterns.interpolatedStringSource("'", [
          'sync pull timed out after ',
          refer('_timeout').property('inSeconds'),
          's',
        ]);
        expect(s, _currentLiteral2);
      });

      test('reproduces a mixed identifier/expression interpolation with a literal quote byte-for-byte', () {
        final s = EmissionPatterns.interpolatedStringSource("'", [
          'compareAndSet under "',
          refer('key'),
          '" built a ',
          refer('_descriptor').property('typeName'),
          ' keyed elsewhere',
        ]);
        expect(s, _currentLiteral3);
      });

      test('reproduces a complex expression interpolation byte-for-byte', () {
        final s = EmissionPatterns.interpolatedStringSource("'", [
          'compareAndSet failed: ',
          refer('AppFailure')
              .property('from')
              .call([refer('error'), refer('stackTrace')])
              .property('message'),
        ]);
        expect(s, _currentLiteral4);
      });
    },
  );
}
