import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// The allocator a renderer gets in a test: the plain symbol, no import.
String plain(Reference reference) => reference.symbol!;

void main() {
  group('renderInvocation', () {
    test('renders the root type, its constructor and every argument', () {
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
    });

    test('a String argument is emitted as a Dart literal', () {
      final out = renderInvocation(
        plain,
        const DurableInvocation(type: 'Duration', arguments: {'label': 'a b'}),
      );
      expect(out, "Duration(label: 'a b')");
    });

    test('a list argument renders each element as source', () {
      final out = renderInvocation(
        plain,
        const DurableInvocation(
          type: 'Duration',
          arguments: {
            'values': ['a', DurableIdentifier('retryBackoff')],
          },
        ),
      );
      expect(out, "Duration(values: ['a', retryBackoff])");
    });

    test('a nested type the policy surface cannot resolve is refused', () {
      expect(
        () =>
            renderInvocation(plain, const DurableInvocation(type: 'DateTime')),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('renderIdentifier', () {
    test('a public top-level identifier passes through', () {
      expect(renderIdentifier('retryBackoff'), 'retryBackoff');
    });

    test('a private identifier is refused at any segment', () {
      expect(() => renderIdentifier('_clock'), throwsA(isA<ZfaMisuseError>()));
      expect(
        () => renderIdentifier('Retry._backoff'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });

  group('DurablePhase', () {
    test('keeps its declared invocation convention and memo flag', () {
      const phase = DurablePhase(
        name: 'issue_refund',
        inputType: 'RefundRequest',
        outputType: 'RefundReceipt',
        serviceField: 'refundRepository',
        executeMethod: 'issue',
        call: DurablePhaseCall.context,
        memoized: true,
      );
      expect(phase.call, DurablePhaseCall.context);
      expect(phase.memoized, isTrue);
      expect(phase.compensateMethod, isNull);
    });
  });
}
