import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_result_boundary.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

const wiredPhases = <DurablePhase>[
  DurablePhase(
    name: 'load',
    inputType: 'LoadOrderIntent',
    outputType: 'Order',
    serviceField: '_orderRepository',
    executeMethod: 'readOrder',
  ),
  DurablePhase(
    name: 'flag',
    inputType: 'Order',
    outputType: 'Order',
    serviceField: '_orderRepository',
    executeMethod: 'flagOrder',
    arguments: <PhaseArgument>[PhaseArgument('step0')],
  ),
];

void main() {
  group('UseCaseResultBoundary — the async archetype Result boundary', () {
    test('carries() admits a wired async chain and a freshness template', () {
      expect(
        UseCaseResultBoundary.carries(
          UseCaseKind.use,
          wiredPhases,
          null,
          null,
          false,
        ),
        isTrue,
      );
      expect(
        UseCaseResultBoundary.carries(
          UseCaseKind.use,
          const <DurablePhase>[],
          null,
          const UseCaseStoreFreshnessSpec(
            serviceField: '_orderRepository',
            portMethod: 'refresh',
            keyExpression: 'intent.orderId',
            freshnessWindow: Duration(minutes: 5),
          ),
          false,
        ),
        isTrue,
      );
    });

    test(
      'carries() refuses stub, body-extension, streaming and sync shapes',
      () {
        expect(
          UseCaseResultBoundary.carries(
            UseCaseKind.use,
            const <DurablePhase>[],
            null,
            null,
            false,
          ),
          isFalse,
          reason: 'the signposted stub keeps execute as its only body',
        );
        expect(
          UseCaseResultBoundary.carries(
            UseCaseKind.use,
            wiredPhases,
            null,
            null,
            true,
          ),
          isFalse,
          reason: 'a body extension owns its body',
        );
        expect(
          UseCaseResultBoundary.carries(
            UseCaseKind.watch,
            wiredPhases,
            null,
            null,
            false,
          ),
          isFalse,
          reason: 'the stream archetype keeps the throwing shape',
        );
        expect(
          UseCaseResultBoundary.carries(
            UseCaseKind.sync,
            wiredPhases,
            null,
            null,
            false,
          ),
          isFalse,
        );
      },
    );

    test('the wired boundary checkpoints ctx and answers Err per phase', () {
      final methods = UseCaseResultBoundary.resultBoundary(
        outputType: 'Order',
        intentType: 'LoadOrderIntent',
        dependencies: const <String>['OrderRepository'],
        phases: wiredPhases,
        typeImports: const <String, String>{},
        storeFreshness: null,
      );
      expect(methods, hasLength(2));
      final out = emit(
        Class(
          (b) => b
            ..name = 'Probe'
            ..methods.addAll(methods),
        ),
      );
      // The boundary method is `call`, async, returning the Result future.
      expect(out, contains('Future<Result<Order, AppFailure>> call('));
      expect(out, contains('override'));
      // The value-form checkpoint runs before the first phase.
      expect(out, contains('final abort = ctx.abortFailure;'));
      expect(out, contains('if (abort != null) {'));
      expect(
        out,
        isNot(contains('if (abort != null) return Result.err(abort);')),
      );
      // An intermediate Err returns here instead of being rethrown.
      expect(out, contains('case Err(:final failure):'));
      expect(out, contains('return Result.err(failure);'));
      // The last phase's Result is returned as-is.
      expect(out, contains('return outcome1;'));
      // The kernel-mirroring try/catch wraps the body.
      expect(out, contains('on ZfaContextAbortedException catch (aborted)'));
      expect(out, contains('on AppFailure catch (failure)'));
      // The execute adapter unwraps the boundary for the kernel hook.
      expect(
        out,
        contains(
          'return (await call(\n'
          '      intent,\n'
          '      ctx,\n'
          '    )).fold((value) => value, (failure) => throw failure);',
        ),
      );
    });

    test('the wired boundary rewrites bare stepInput but preserves literals and property accesses (#2285)', () {
      // zuraffa_codegen#2285: the boundary's ephemeral rewrite is AST-aware —
      // a string literal `'stepInput'` and a property access
      // `_orderRepository.stepInput` are preserved verbatim; the bare
      // identifier still rewrites to `intent`.
      final phases = <DurablePhase>[
        DurablePhase(
          name: 'load',
          inputType: 'LoadOrderIntent',
          outputType: 'Order',
          serviceField: '_orderRepository',
          executeMethod: 'readOrder',
          arguments: const [
            PhaseArgument('stepInput'), // bare -> intent
            PhaseArgument("'stepInput'"), // literal -> preserved
            PhaseArgument(
              '_orderRepository.stepInput',
            ), // property -> preserved
          ],
        ),
      ];
      final methods = UseCaseResultBoundary.resultBoundary(
        outputType: 'Order',
        intentType: 'LoadOrderIntent',
        dependencies: const <String>['OrderRepository'],
        phases: phases,
        typeImports: const <String, String>{},
        storeFreshness: null,
      );
      final out = emit(
        Class(
          (b) => b
            ..name = 'Probe'
            ..methods.addAll(methods),
        ),
      );
      expect(
        out,
        matches(
          RegExp(
            r"_orderRepository\.readOrder\(\s*intent,\s*'stepInput',\s*"
            r'_orderRepository\.stepInput,\s*',
          ),
        ),
      );
      expect(out, isNot(contains('_orderRepository.intent')));
    });

    test(
      'the freshness boundary answers Ok from cache and commits only Ok',
      () {
        final methods = UseCaseResultBoundary.resultBoundary(
          outputType: 'Order',
          intentType: 'LoadOrderIntent',
          dependencies: const <String>['OrderRepository'],
          phases: const <DurablePhase>[],
          typeImports: const <String, String>{},
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_orderRepository',
            portMethod: 'refresh',
            keyExpression: 'intent.orderId',
            freshnessWindow: Duration(minutes: 5),
          ),
        );
        final out = emit(
          Class(
            (b) => b
              ..name = 'Probe'
              ..methods.addAll(methods),
          ),
        );
        expect(out, contains('final abort = ctx.abortFailure;'));
        expect(out, contains('return Result.ok(cached);'));
        expect(out, contains('case Err(:final failure):'));
        expect(out, contains('_zfaStore.upsert<Order>('));
        expect(out, contains('_zfaStore.patch<Order>('));
        expect(out, contains('return Result.ok(value);'));
      },
    );

    test('the freshness boundary allocates the storeType import and contains '
        'AppFailure in the kernel try/catch (#1338)', () {
      // The freshness body runs in `Result` space under the kernel's typed
      // try/catch (1823bd41, zuraffa_codegen#1338): a throwing context abort
      // or `AppFailure` answers `Err` instead of escaping the boundary, and a
      // raw catch-all stays out. The explicit abort checkpoint still
      // short-circuits a pre-cancelled context.
      final methods = UseCaseResultBoundary.resultBoundary(
        outputType: 'Order',
        intentType: 'LoadOrderIntent',
        dependencies: const <String>['OrderRepository'],
        phases: const <DurablePhase>[],
        typeImports: const <String, String>{},
        storeFreshness: const UseCaseStoreFreshnessSpec(
          serviceField: '_orderRepository',
          portMethod: 'refresh',
          keyExpression: 'intent.orderId',
          freshnessWindow: Duration(minutes: 5),
        ),
      );
      final out = emit(
        Class(
          (b) => b
            ..name = 'Probe'
            ..methods.addAll(methods),
        ),
      );
      expect(out, contains('on AppFailure catch (failure)'));
      expect(out, contains('on ZfaContextAbortedException catch (aborted)'));
      expect(out, isNot(contains('on Object catch')));
      // The explicit abort checkpoint still short-circuits a pre-cancelled ctx.
      expect(out, contains('final abort = ctx.abortFailure;'));
      expect(out, contains('if (abort != null) {'));
      expect(
        out,
        isNot(contains('if (abort != null) return Result.err(abort);')),
      );
    });

    test('boundaryTry mirrors the kernel template catch clauses', () {
      final wrapped = UseCaseResultBoundary.boundaryTry('  final _ = 1;');
      expect(wrapped, startsWith('try {'));
      expect(
        wrapped,
        contains('} on ZfaContextAbortedException catch (aborted) {'),
      );
      expect(wrapped, contains('  return Result.err(aborted.failure);'));
      expect(wrapped, contains('} on AppFailure catch (failure) {'));
      expect(wrapped, endsWith('}'));
    });

    test(
      'wiredInjected maps field names and refuses an unknown phase port',
      () {
        final injected = UseCaseResultBoundary.wiredInjected(const <String>[
          'OrderRepository',
        ], wiredPhases);
        expect(injected, <String, String>{
          '_orderRepository': 'OrderRepository',
        });

        final stray = <DurablePhase>[
          const DurablePhase(
            name: 'audit',
            inputType: 'LoadOrderIntent',
            outputType: 'Order',
            serviceField: '_auditLog',
            executeMethod: 'record',
          ),
        ];
        expect(
          () => UseCaseResultBoundary.wiredInjected(const <String>[
            'OrderRepository',
          ], stray),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (e) => e.message,
                  'message',
                  contains('phase "audit" calls "_auditLog"'),
                )
                .having(
                  (e) => e.message,
                  'message',
                  contains('names no injected dependency'),
                ),
          ),
        );
      },
    );

    test(
      'ephemeralTail maps every accepted convention and refuses runtime',
      () {
        const phase = DurablePhase(
          name: 'load',
          inputType: 'LoadOrderIntent',
          outputType: 'Order',
          serviceField: '_orderRepository',
          executeMethod: 'readOrder',
        );
        expect(
          UseCaseResultBoundary.ephemeralTail(DurablePhaseCall.context, phase),
          <String>['ctx'],
        );
        expect(
          UseCaseResultBoundary.ephemeralTail(
            DurablePhaseCall.namedContext,
            phase,
          ),
          <String>['context: ctx'],
        );
        expect(
          UseCaseResultBoundary.ephemeralTail(
            DurablePhaseCall.requestIdContext,
            phase,
          ),
          <String>['requestId: ctx.traceId', 'context: ctx'],
        );
        expect(
          () => UseCaseResultBoundary.ephemeralTail(
            DurablePhaseCall.phaseRuntime,
            phase,
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('phase "load" uses the "phaseRuntime" convention'),
            ),
          ),
        );
      },
    );

    test(
      'requireServiceField admits an injected field, refuses a stray one',
      () {
        expect(
          () => UseCaseResultBoundary.requireServiceField(
            const <String>['OrderRepository'],
            '_orderRepository',
            'storeFreshness',
          ),
          returnsNormally,
        );
        expect(
          () => UseCaseResultBoundary.requireServiceField(
            const <String>['OrderRepository'],
            '_zfaStore',
            'storeFreshness',
          ),
          throwsA(
            isA<ZfaMisuseError>().having(
              (e) => e.message,
              'message',
              contains('storeFreshness calls "_zfaStore"'),
            ),
          ),
        );
      },
    );

    test('the freshness boundary allocates the storeType import for a distinct type', () {
      // zuraffa_codegen#2167: freshnessBoundaryBody interpolated `storeType`
      // into read<>/patch<>/descriptor/diff as a raw string, so the allocator
      // never saw the type and the emitted library was missing its import.
      final methods = UseCaseResultBoundary.resultBoundary(
        outputType: 'Price',
        intentType: 'LoadOrderIntent',
        dependencies: const <String>['OrderRepository'],
        phases: const <DurablePhase>[],
        typeImports: const <String, String>{
          'CachedPrice': 'package:models/models.dart',
        },
        storeFreshness: const UseCaseStoreFreshnessSpec(
          serviceField: '_orderRepository',
          portMethod: 'refresh',
          keyExpression: 'intent.orderId',
          freshnessWindow: Duration(minutes: 5),
          storeType: 'CachedPrice',
        ),
      );
      final out = emit(
        Class(
          (b) => b
            ..name = 'Probe'
            ..methods.addAll(methods),
        ),
      );
      expect(
        out,
        contains("import 'package:models/models.dart';"),
        reason: 'the storeType import must be allocated, not interpolated',
      );
      expect(out, contains('CachedPrice'));
    });
  });
}
