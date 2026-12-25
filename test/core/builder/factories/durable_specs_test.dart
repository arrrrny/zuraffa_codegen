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

  group('DurablePhaseCall hints', () {
    Set<String> named(String hint) => hint
        .split(RegExp(r',| or '))
        .map((name) => name.replaceAll('"', '').trim())
        .toSet();

    test('the ephemeral hint names exactly the non-runtime conventions', () {
      expect(named(DurablePhaseCall.ephemeralHint), {
        for (final call in DurablePhaseCall.values)
          if (call != DurablePhaseCall.phaseRuntime) call.name,
      });
    });

    test('the grammar hint names every convention', () {
      expect(named(DurablePhaseCall.grammarHint), {
        for (final call in DurablePhaseCall.values) call.name,
      });
    });
  });

  group('resolvedPhaseCall', () {
    DurablePhase phase({
      String serviceField = 'inventoryRepository',
      String executeMethod = 'reserve',
      List<PhaseArgument>? arguments,
      DurablePhaseCall? call,
    }) => DurablePhase(
      name: 'reserve_stock',
      inputType: 'ReserveRequest',
      outputType: 'Reservation',
      serviceField: serviceField,
      executeMethod: executeMethod,
      arguments: arguments,
      call: call,
    );

    const repository = {'inventoryRepository': 'InventoryRepository'};
    const service = {'pricingService': 'PricingService'};

    // The inferred convention is a function of the dependency type alone:
    // a generated repository contract is context-last, everything else keeps
    // the requestId convention, and an unregistered field cannot be a
    // repository.
    final inferenceRows =
        <
          ({
            String label,
            String serviceField,
            Map<String, String> injected,
            DurablePhaseCall expected,
          })
        >[
          (
            label: 'a repository',
            serviceField: 'inventoryRepository',
            injected: repository,
            expected: DurablePhaseCall.context,
          ),
          (
            label: 'a service',
            serviceField: 'pricingService',
            injected: service,
            expected: DurablePhaseCall.requestIdContext,
          ),
          (
            label: 'an unregistered dependency',
            serviceField: 'unknown',
            injected: repository,
            expected: DurablePhaseCall.requestIdContext,
          ),
        ];
    for (final row in inferenceRows) {
      test('${row.label} infers ${row.expected.name}', () {
        final resolved = resolvedPhaseCall(
          phase(serviceField: row.serviceField),
          row.injected,
          const [],
        );
        expect(resolved.call, row.expected);
        expect(resolved.arguments, ['stepInput']);
      });
    }

    test('a repository point read addresses the single identity field', () {
      final resolved = resolvedPhaseCall(
        phase(executeMethod: 'getById'),
        repository,
        const ['orderId'],
      );
      expect(resolved.call, DurablePhaseCall.context);
      expect(resolved.arguments, ['stepInput.orderId']);
    });

    test('a composite identity refuses the getById guess', () {
      expect(
        () => resolvedPhaseCall(
          phase(executeMethod: 'getById'),
          repository,
          const ['tenantId', 'orderId'],
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            allOf(contains('tenantId'), contains('orderId')),
          ),
        ),
      );
    });

    test('getByKey is refused because the key record shape is unknown', () {
      expect(
        () => resolvedPhaseCall(
          phase(executeMethod: 'getByKey'),
          repository,
          const ['orderId'],
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            contains('getByKey'),
          ),
        ),
      );
    });

    test('an explicit call convention wins over the inferred one', () {
      final resolved = resolvedPhaseCall(
        phase(call: DurablePhaseCall.requestIdContext),
        repository,
        const [],
      );
      expect(resolved.call, DurablePhaseCall.requestIdContext);
      expect(resolved.arguments, ['stepInput']);
    });

    test('explicit arguments are passed through untouched', () {
      final resolved = resolvedPhaseCall(
        phase(
          executeMethod: 'getById',
          arguments: const [PhaseArgument('stepInput.key')],
        ),
        repository,
        const ['orderId'],
      );
      expect(resolved.arguments, ['stepInput.key']);
    });

    group('mapped arguments', () {
      // zuraffa_codegen#947: a phase argument can name the callee's parameter
      // instead of relying on the operator's list order. The generated
      // repository contract is known here, so its own parameter order is the
      // authority.
      DurablePhase mapped({
        String serviceField = 'inventoryRepository',
        String executeMethod = 'patch',
        required List<PhaseArgument> arguments,
      }) => DurablePhase(
        name: 'adjust',
        inputType: 'AdjustStock',
        outputType: 'Stock',
        serviceField: serviceField,
        executeMethod: executeMethod,
        arguments: arguments,
      );

      test('are ordered by the repository contract', () {
        final resolved = resolvedPhaseCall(
          mapped(
            arguments: const [
              PhaseArgument.mapped(
                expression: 'stepInput.delta',
                parameter: 'delta',
              ),
              PhaseArgument.mapped(
                expression: 'stepInput.sku',
                parameter: 'id',
              ),
            ],
          ),
          repository,
          const [],
        );
        expect(resolved.call, DurablePhaseCall.context);
        expect(resolved.arguments, ['stepInput.sku', 'stepInput.delta']);
      });

      test('a parameter the contract does not declare is refused', () {
        expect(
          () => resolvedPhaseCall(
            mapped(
              arguments: const [
                PhaseArgument.mapped(
                  expression: 'stepInput.sku',
                  parameter: 'sku',
                ),
              ],
            ),
            repository,
            const [],
          ),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (e) => e.message,
                  'message',
                  allOf(contains('"sku"'), contains('InventoryRepository')),
                )
                .having((e) => e.fixHint, 'fixHint', contains('id, delta')),
          ),
        );
      });

      test('a parameter mapped twice is refused', () {
        expect(
          () => resolvedPhaseCall(
            mapped(
              arguments: const [
                PhaseArgument.mapped(
                  expression: 'stepInput.sku',
                  parameter: 'id',
                ),
                PhaseArgument.mapped(
                  expression: 'stepInput.otherSku',
                  parameter: 'id',
                ),
              ],
            ),
            repository,
            const [],
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('"id" twice'),
            ),
          ),
        );
      });

      test('a contract parameter left unmapped is refused', () {
        expect(
          () => resolvedPhaseCall(
            mapped(
              arguments: const [
                PhaseArgument.mapped(
                  expression: 'stepInput.sku',
                  parameter: 'id',
                ),
              ],
            ),
            repository,
            const [],
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('"delta"'),
            ),
          ),
        );
      });

      test('mixing mapped and plain arguments is refused', () {
        expect(
          () => resolvedPhaseCall(
            mapped(
              arguments: const [
                PhaseArgument('stepInput.sku'),
                PhaseArgument.mapped(
                  expression: 'stepInput.delta',
                  parameter: 'delta',
                ),
              ],
            ),
            repository,
            const [],
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('mixes'),
            ),
          ),
        );
      });

      test('a non-repository dependency keeps the declared order', () {
        final resolved = resolvedPhaseCall(
          mapped(
            serviceField: 'pricingService',
            executeMethod: 'quote',
            arguments: const [
              PhaseArgument.mapped(
                expression: 'stepInput.b',
                parameter: 'second',
              ),
              PhaseArgument.mapped(
                expression: 'stepInput.a',
                parameter: 'first',
              ),
            ],
          ),
          service,
          const [],
        );
        expect(resolved.call, DurablePhaseCall.requestIdContext);
        expect(resolved.arguments, ['stepInput.b', 'stepInput.a']);
      });

      test('a repository method outside the contract keeps the order', () {
        final resolved = resolvedPhaseCall(
          mapped(
            executeMethod: 'count',
            arguments: const [
              PhaseArgument.mapped(
                expression: 'stepInput.a',
                parameter: 'second',
              ),
              PhaseArgument.mapped(
                expression: 'stepInput.b',
                parameter: 'first',
              ),
            ],
          ),
          repository,
          const [],
        );
        expect(resolved.arguments, ['stepInput.a', 'stepInput.b']);
      });
    });
  });

  group('DurableCodec', () {
    test('a receiver marks a declaration method and carries no import', () {
      const fn = DurableCodec('decodeOut', importUri: 'codecs.dart');
      const method = DurableCodec('decodeOut', receiver: '_decl');
      expect(fn.isMethod, isFalse);
      expect(fn.importUri, 'codecs.dart');
      expect(fn.receiver, isNull);
      expect(method.isMethod, isTrue);
      expect(method.receiver, '_decl');
      expect(method.importUri, isNull);
    });

    test('hasCustomCodec is true for any one of the four hooks', () {
      DurablePhase phase({
        DurableCodec? decodeInput,
        DurableCodec? encodeInput,
        DurableCodec? decodeOutput,
        DurableCodec? encodeOutput,
      }) => DurablePhase(
        name: 'run',
        inputType: 'In',
        outputType: 'Out',
        serviceField: '_decl',
        executeMethod: 'run',
        decodeInput: decodeInput,
        encodeInput: encodeInput,
        decodeOutput: decodeOutput,
        encodeOutput: encodeOutput,
      );

      expect(phase().hasCustomCodec, isFalse);
      expect(
        phase(decodeInput: const DurableCodec('d')).hasCustomCodec,
        isTrue,
      );
      expect(
        phase(encodeInput: const DurableCodec('e')).hasCustomCodec,
        isTrue,
      );
      expect(
        phase(decodeOutput: const DurableCodec('d')).hasCustomCodec,
        isTrue,
      );
      expect(
        phase(encodeOutput: const DurableCodec('e')).hasCustomCodec,
        isTrue,
      );
    });
  });
}
