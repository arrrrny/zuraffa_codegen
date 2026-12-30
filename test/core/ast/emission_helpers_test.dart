import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/emission_helpers.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

/// Renders a single method body through the generator's real pipeline
/// ([CodeBuilderFactory.emit]) so the comparison is byte-for-byte on the
/// formatted result.
String _render(Code body) {
  final lib = Library(
    (b) => b.body.add(
      Method(
        (m) => m
          ..name = '_f'
          ..returns = refer('void')
          ..body = body,
      ),
    ),
  );
  return CodeBuilderFactory.emit(lib);
}

// Raw strings: the generated bodies carry a literal `$T` (an interpolation in
// the emitted code), so the expected text must not interpolate in this test.
const _requireCurrent = r'''
final service = resolve<T>();
if (service == null) {
  throw ZfaMisuseError(
    'ZfaContainer has no $T service registered',
    fixHint: 'Register it with ZfaContainer.register before resolving',
  );
}
return service;''';

const _envelopeCurrent = r'''
final decoded = jsonDecode(response.body);
if (decoded is! Map) {
  return Err<ZfaSyncPull<T, K>, AppFailure>(
    AppFailure.boundaryViolation(
      message: 'sync pull answered a non-object body',
      violations: const <FieldViolation>[],
      code: 'sync.pull.body',
    ),
  );
}
final envelope = Map<String, Object?>.from(decoded);''';

/// `const <FieldViolation>[]` as a value expression.
Expression _emptyFieldViolations() => literalConstList([], refer('FieldViolation'));

void main() {
  group('EmissionPatterns.requireService', () {
    test('reproduces the current _require body byte-for-byte', () {
      final actual = _render(
        EmissionPatterns.requireService(
          variable: 'service',
          resolveExpression: InvokeExpression.newOf(
            refer('resolve'),
            const <Expression>[],
            const <String, Expression>{},
            [refer('T')],
          ),
          throwExpression: refer('ZfaMisuseError').call(
            [literalString('ZfaContainer has no \$T service registered')],
            {
              'fixHint': literalString(
                'Register it with ZfaContainer.register before resolving',
              ),
            },
          ),
          returnExpression: refer('service'),
        ),
      );
      expect(actual, _render(Code(_requireCurrent)));
    });
  });

  group('EmissionPatterns.jsonEnvelope', () {
    test('reproduces the current envelope decode byte-for-byte', () {
      final nonObjectReturn = EmissionPatterns.returnErr(
        [
          TypeReference(
            (b) => b
              ..symbol = 'ZfaSyncPull'
              ..types.addAll([refer('T'), refer('K')]),
          ),
          refer('AppFailure'),
        ],
        refer('AppFailure').property('boundaryViolation').call(
          [],
          {
            'message': literalString('sync pull answered a non-object body'),
            'violations': _emptyFieldViolations(),
            'code': literalString('sync.pull.body'),
          },
        ),
      );
      final actual = _render(
        EmissionPatterns.jsonEnvelope(
          bodyExpression: refer('response').property('body'),
          decodedVar: 'decoded',
          nonObjectReturn: nonObjectReturn,
          envelopeVar: 'envelope',
        ),
      );
      expect(actual, _render(Code(_envelopeCurrent)));
    });
  });

  group('EmissionPatterns.tryCatch', () {
    test('assembles a try/catch returning Result.err byte-for-byte', () {
      const current = r'''
try {
  final x = compute();
  return Result<T?, AppFailure>.ok(x);
} on Object catch (error, stackTrace) {
  return Result<T?, AppFailure>.err(
    AppFailure.storage(
      message: 'compareAndSet failed: static',
      code: 'store.cas.failed',
    ),
  );
}''';
      final actual = _render(
        EmissionPatterns.tryCatch(
          body: Block.of([
            declareFinal('x')
                .assign(refer('compute').call(const <Expression>[]))
                .statement,
            EmissionPatterns.resultOk(
              [refer('T?'), refer('AppFailure')],
              refer('x'),
            ),
          ]),
          catches: [
            CatchSpec(
              refer('Object'),
              'error',
              'stackTrace',
              Block.of([
                EmissionPatterns.resultErr(
                  [refer('T?'), refer('AppFailure')],
                  refer('AppFailure').property('storage').call(
                    const <Expression>[],
                    {
                      'message': literalString(
                        'compareAndSet failed: static',
                      ),
                      'code': literalString('store.cas.failed'),
                    },
                  ),
                ),
              ]),
            ),
          ],
        ),
      );
      expect(actual, _render(Code(current)));
    });
  });

  group('EmissionPatterns.guardReturn', () {
    test('emits an if-guard returning an Err byte-for-byte', () {
      const current = r'''
if (decoded is! Map) {
  return Err<ZfaSyncPull<T, K>, AppFailure>(
    AppFailure.boundaryViolation(
      message: 'sync pull answered a non-object body',
      code: 'sync.pull.body',
    ),
  );
}''';
      final actual = _render(
        EmissionPatterns.guardReturn(
          refer('decoded').isNotA(refer('Map')),
          EmissionPatterns.returnErr(
            [
              TypeReference(
                (b) => b
                  ..symbol = 'ZfaSyncPull'
                  ..types.addAll([refer('T'), refer('K')]),
              ),
              refer('AppFailure'),
            ],
            refer('AppFailure').property('boundaryViolation').call(
              [],
              {
                'message': literalString(
                  'sync pull answered a non-object body',
                ),
                'code': literalString('sync.pull.body'),
              },
            ),
          ),
        ),
      );
      expect(actual, _render(Code(current)));
    });
  });
}