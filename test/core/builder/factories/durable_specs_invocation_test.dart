import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs_invocation.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// The allocator a renderer gets in a test: the plain symbol, no import.
String plain(Reference reference) => reference.symbol!;

void main() {
  group('durable_specs_invocation', () {
    test('the invocation model holds its fields', () {
      const invocation = DurableInvocation(
        type: 'Duration',
        constructor: 'milliseconds',
        arguments: {'milliseconds': 5},
      );
      expect(invocation.type, 'Duration');
      expect(invocation.constructor, 'milliseconds');
      expect(invocation.arguments['milliseconds'], 5);
      const unnamed = DurableInvocation(type: 'Duration');
      expect(unnamed.constructor, isNull);
      expect(unnamed.arguments, isEmpty);
      const identifier = DurableIdentifier('retryBackoff');
      expect(identifier.name, 'retryBackoff');
    });

    test(
      'renderInvocation renders the root type, its constructor and arguments',
      () {
        final out = renderInvocation(
          plain,
          const DurableInvocation(
            type: 'ZfaTaskRetryPolicy',
            constructor: 'exponential',
            arguments: {
              'maxDelay': DurableInvocation(
                type: 'Duration',
                arguments: {'seconds': 5},
              ),
              'maxAttempts': 3,
            },
          ),
          root: refer('ZfaTaskRetryPolicy'),
        );
        expect(
          out,
          'ZfaTaskRetryPolicy.exponential('
          'maxDelay: Duration(seconds: 5), maxAttempts: 3)',
        );
      },
    );

    test('renderArgument renders a String literal, an identifier, a nested '
        'invocation and a list', () {
      expect(
        renderInvocation(
          plain,
          const DurableInvocation(
            type: 'Duration',
            arguments: {'label': 'a b'},
          ),
        ),
        "Duration(label: 'a b')",
      );
      expect(
        renderInvocation(
          plain,
          const DurableInvocation(
            type: 'Duration',
            arguments: {
              'values': ['a', DurableIdentifier('retryBackoff')],
            },
          ),
        ),
        "Duration(values: ['a', retryBackoff])",
      );
      expect(
        renderInvocation(
          plain,
          const DurableInvocation(
            type: 'Duration',
            arguments: {
              'nested': DurableInvocation(
                type: 'Duration',
                arguments: {'hours': 1},
              ),
            },
          ),
        ),
        'Duration(nested: Duration(hours: 1))',
      );
    });

    test('renderIdentifier refuses a library-private name and renders a public '
        'one', () {
      expect(
        () => renderIdentifier('_retryBackoff'),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(
        () => renderIdentifier('Retry._backoff'),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(renderIdentifier('retryBackoff'), 'retryBackoff');
      expect(renderIdentifier('Retry.backoff'), 'Retry.backoff');
    });

    test('renderInvocation refuses an unresolvable nested type without a root', () {
      expect(
        () => renderInvocation(
          plain,
          const DurableInvocation(type: 'DateTime', arguments: {}),
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
      // With an explicit root the invocation renders under that root instead of
      // its own type; a root also bypasses the resolvable-type refusal.
      expect(
        renderInvocation(
          plain,
          const DurableInvocation(type: 'DateTime', arguments: {}),
          root: refer('Something'),
        ),
        'Something()',
      );
    });
  });
}
