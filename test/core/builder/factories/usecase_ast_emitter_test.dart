import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:code_builder/code_builder.dart' as cb;
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/proof_diagnostic.dart';

/// One phase of a durable spec, with hand-written codecs so the shared
/// fixtures need no generated wire types.
const _phase = DurablePhaseSpec(
  name: 'issue_refund',
  inputType: 'RefundRequest',
  outputType: 'RefundReceipt',
  executeExpression: '(phaseInput, runtime) async => Result.ok(phaseInput)',
);

/// A durable [UseCaseEmissionSpec] with a deterministic, input-derived identity.
UseCaseEmissionSpec durableSpec({
  List<String> identityFields = const <String>[
    'tenantId',
    'refundId',
    'deadline',
  ],
  String? identityExpression,
  List<UseCaseDependencySpec> dependencies = const <UseCaseDependencySpec>[],
  int taskVersion = 1,
  List<DurablePhaseSpec> phases = const <DurablePhaseSpec>[_phase],
}) => UseCaseEmissionSpec(
  name: 'ProcessRefund',
  inputType: 'RefundIntent',
  outputType: 'RefundReceipt',
  isDurable: true,
  taskVersion: taskVersion,
  dependencies: dependencies,
  identityFields: identityFields,
  identityExpression: identityExpression,
  phases: phases,
);

/// [durableSpec] with [identityExpression] replacing its identity fields.
UseCaseEmissionSpec _withIdentityExpression(String identityExpression) =>
    durableSpec(
      identityFields: const <String>[],
      identityExpression: identityExpression,
    );

void main() {
  final emitter = UseCaseAstEmitter();

  group('UseCaseAstEmitter.validate — ZFA009 durable task identity', () {
    test(
      'a standard (non-durable) spec has no durable identity to validate',
      () {
        expect(
          emitter.validate(
            const UseCaseEmissionSpec(
              name: 'GetProduct',
              inputType: 'GetProductIntent',
              outputType: 'Product',
              executeExpression: 'Result.ok(Product.empty)',
            ),
          ),
          isEmpty,
        );
      },
    );

    test('a durable spec with input-derived identity fields is valid', () {
      expect(emitter.validate(durableSpec()), isEmpty);
    });

    test('a durable spec with no identity at all is rejected', () {
      final diagnostics = emitter.validate(
        durableSpec(identityFields: const <String>[]),
      );

      expect(diagnostics, hasLength(1));
      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.message, contains('missing'));
      expect(diagnostics.single.fixHint, startsWith('--> fix:'));
    });

    test('blank or non-identifier identity fields are rejected', () {
      for (final bad in const <List<String>>[
        <String>[''],
        <String>['   '],
        <String>['tenant id'],
      ]) {
        final diagnostics = emitter.validate(durableSpec(identityFields: bad));
        expect(diagnostics.single.code, 'ZFA009', reason: 'fields: $bad');
        expect(diagnostics.single.message, contains('invalid'));
      }
    });

    test('duplicate identity fields are rejected', () {
      final diagnostics = emitter.validate(
        durableSpec(identityFields: const <String>['orderId', 'orderId']),
      );

      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.message, contains('duplicate'));
    });

    test('a syntactically invalid identityExpression is rejected', () {
      final diagnostics = emitter.validate(
        _withIdentityExpression("(input) => <String, Object?>{'id': }"),
      );

      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.message, contains('syntactically invalid'));
    });

    test('an empty-map identityExpression is rejected', () {
      final diagnostics = emitter.validate(
        _withIdentityExpression('(input) => <String, Object?>{}'),
      );

      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.message, contains('non-empty'));
    });

    test('a bare empty map body (no closure) is rejected too', () {
      final diagnostics = emitter.validate(
        _withIdentityExpression('<String, Object?>{}'),
      );

      expect(diagnostics.single.code, 'ZFA009');
      // 1823bd41 inspects the wrapper body, so a bare empty map answers the
      // 'non-empty' diagnostic (usecase_ast_validator.dart), matching the
      // closure case above, instead of falling through to 'does not reference'.
      expect(diagnostics.single.message, contains('non-empty'));
    });

    final nonDeterministicCases = <String, String>{
      'DateTime.now()': 'DateTime.now',
      'DateTime.timestamp()': 'DateTime.timestamp',
      'Uuid().v4()': 'Uuid',
      'Ulid().toString()': 'Ulid',
      'Random().nextInt(9)': 'Random',
      'Stopwatch().elapsedMicroseconds': 'Stopwatch',
      'Object.hash(input.tenantId, input.refundId)': 'Object.hash',
      'Object.hashAll(<Object?>[input.refundId])': 'Object.hashAll',
    };
    for (final entry in nonDeterministicCases.entries) {
      test('an identityExpression using ${entry.key} is rejected', () {
        final diagnostics = emitter.validate(
          _withIdentityExpression(
            "(input) => <String, Object?>{'id': input.refundId, "
            "'nonce': ${entry.key}}",
          ),
        );

        final zfa009 = diagnostics.where((d) => d.code == 'ZFA009');
        expect(zfa009, isNotEmpty);
        expect(
          zfa009.any((d) => d.message.contains(entry.value)),
          isTrue,
          reason: 'expected a diagnostic naming ${entry.value}',
        );
      });
    }

    test('an identityExpression that ignores input is rejected', () {
      final diagnostics = emitter.validate(
        _withIdentityExpression(
          "(input) => const <String, Object?>{'scope': 'global'}",
        ),
      );

      expect(diagnostics.single.code, 'ZFA009');
      expect(diagnostics.single.message, contains('does not reference'));
    });

    test('a map body (not a closure) referencing input is accepted', () {
      expect(
        emitter.validate(
          _withIdentityExpression("<String, Object?>{'id': input.refundId}"),
        ),
        isEmpty,
      );
    });

    test('every finding is an error-severity ZFA009 ProofDiagnostic', () {
      final diagnostics = emitter.validate(
        _withIdentityExpression(
          "(input) => <String, Object?>{'n': DateTime.now()}",
        ),
      );

      for (final diagnostic in diagnostics) {
        expect(diagnostic.code, 'ZFA009');
        expect(diagnostic.severity, ProofSeverity.error);
        expect(diagnostic.filePath, UseCaseAstEmitter.specLocation);
        expect(diagnostic.fixHint, startsWith('--> fix:'));
      }
    });
  });

  group('UseCaseAstEmitter structural validation', () {
    test(
      'an empty or non-PascalCase name raises an actionable ArgumentError',
      () {
        for (final bad in const <String>['', '  ', 'fetchOrder', '1Fetch']) {
          expect(
            () => emitter.emit(
              UseCaseEmissionSpec(
                name: bad,
                inputType: 'I',
                outputType: 'O',
                executeExpression: 'Result.ok(input)',
              ),
            ),
            throwsA(
              isA<ArgumentError>().having(
                (e) => e.message.toString(),
                'message',
                contains('--> fix:'),
              ),
            ),
            reason: 'name: "$bad"',
          );
        }
      },
    );

    test('an Impl-suffixed use case name is refused', () {
      expect(
        () => emitter.emit(
          const UseCaseEmissionSpec(
            name: 'FetchOrderImpl',
            inputType: 'FetchOrderInput',
            outputType: 'Order',
            executeExpression: 'Result.ok(Order())',
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('--> fix:'),
          ),
        ),
      );
    });

    test('an Impl-suffixed dependency type is refused', () {
      expect(
        () => emitter.emit(
          const UseCaseEmissionSpec(
            name: 'FetchOrder',
            inputType: 'FetchOrderInput',
            outputType: 'Order',
            dependencies: <UseCaseDependencySpec>[
              UseCaseDependencySpec(
                type: 'OrderRepositoryImpl',
                name: 'orderRepository',
              ),
            ],
            executeExpression: 'orderRepository.find(input, context)',
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('Impl'),
          ),
        ),
      );
    });

    test('a standard spec without an executeExpression is refused', () {
      expect(
        () => emitter.emit(
          const UseCaseEmissionSpec(
            name: 'FetchOrder',
            inputType: 'FetchOrderInput',
            outputType: 'Order',
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('a durable spec with no phases, a bad version or blank phase fields is refused', () {
      expect(
        () => emitter.emit(
          durableSpec(
            identityFields: const <String>['id'],
            phases: const <DurablePhaseSpec>[],
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('at least one'),
          ),
        ),
      );
      expect(
        () => emitter.emit(durableSpec(taskVersion: 0)),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => emitter.emit(
          durableSpec(
            phases: const <DurablePhaseSpec>[
              DurablePhaseSpec(
                name: 'step',
                inputType: '',
                outputType: 'O',
                executeExpression: 'Result.ok(phaseInput)',
              ),
            ],
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test(
      'duplicate dependency names and duplicate phase names are refused',
      () {
        expect(
          () => emitter.emit(
            durableSpec(
              dependencies: const <UseCaseDependencySpec>[
                UseCaseDependencySpec(type: 'ALedger', name: 'ledger'),
                UseCaseDependencySpec(type: 'BLedger', name: 'ledger'),
              ],
            ),
          ),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message.toString(),
              'message',
              contains('Duplicate dependency'),
            ),
          ),
        );
        expect(
          () => emitter.emit(
            durableSpec(
              phases: const <DurablePhaseSpec>[
                DurablePhaseSpec(
                  name: 'step',
                  inputType: 'I',
                  outputType: 'O',
                  executeExpression: 'Result.ok(phaseInput)',
                ),
                DurablePhaseSpec(
                  name: 'step',
                  inputType: 'O',
                  outputType: 'O',
                  executeExpression: 'Result.ok(phaseInput)',
                ),
              ],
            ),
          ),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.message.toString(),
              'message',
              contains('Duplicate durable phase'),
            ),
          ),
        );
      },
    );
  });

  group('UseCaseAstEmitter emission', () {
    test('a durable spec emits the class and the registry helper', () {
      final source = emitter.emit(durableSpec());

      expect(source, startsWith('// GENERATED BY zuraffa_codegen'));
      expect(source, contains("import 'package:zuraffa_core/durable.dart';"));
      expect(
        source,
        isNot(contains("import 'package:zuraffa_core/runtime.dart';")),
        reason:
            'a durable-only file uses nothing from runtime.dart; an unused '
            'import fails the compiles-clean gate under --fatal-infos',
      );
      expect(
        source,
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      );
      expect(
        source,
        containsIgnoringWhitespace(
          'final class ProcessRefundUseCase\n'
          '    extends ZfaDurableUseCase<RefundIntent, RefundReceipt> {',
        ),
      );
      expect(
        source,
        containsIgnoringWhitespace(
          '@override\n'
          '  ZfaTask<RefundIntent, RefundReceipt> buildTask(',
        ),
      );
      expect(source, contains('const ProcessRefundUseCase(super.runner);'));
      expect(source, contains("name: 'ProcessRefund',"));
      expect(source, contains('version: 1,'));
      expect(source, contains('void registerProcessRefundDurableTask('));
      expect(
        source,
        contains('registry.register<RefundIntent, RefundReceipt>('),
      );
      expect(source, contains("taskName: 'ProcessRefund',"));
      expect(source, contains('buildTask: useCase.buildTask,'));
      // Directives are emitted in sorted order.
      expect(
        source.indexOf('package:zorphy_annotation/zorphy_annotation.dart'),
        lessThan(source.indexOf('package:zuraffa_core/durable.dart')),
      );
    });

    test('identityFields become a sorted extractIdentity map over input', () {
      final source = emitter.emit(durableSpec());

      expect(
        source,
        containsIgnoringWhitespace(
          'extractIdentity: (input) => <String, Object?>{\n'
          "        'deadline': _zfaIdentityWireValue(input.deadline),\n"
          "        'refundId': _zfaIdentityWireValue(input.refundId),\n"
          "        'tenantId': _zfaIdentityWireValue(input.tenantId),\n"
          '      },',
        ),
      );
      expect(
        source,
        contains('static Object? _zfaIdentityWireValue(Object? value)'),
      );
    });

    test(
      'identityExpression is emitted verbatim and wins over identityFields',
      () {
        final source = emitter.emit(
          durableSpec(
            identityExpression: "(input) => <String, Object?>{'key': '\${input.tenantId}:\${input.refundId}'}",
          ),
        );

        expect(
          source,
          containsIgnoringWhitespace(
            "'key': '\${input.tenantId}:\${input.refundId}'",
          ),
        );
        expect(source, isNot(contains("'deadline': input.deadline")));
        expect(
          source,
          isNot(contains('_zfaIdentityWireValue')),
          reason:
              'a hand-written identityExpression does not use the helper, '
              'and an unused private function fails --fatal-infos',
        );
      },
    );

    test('a map-body identityExpression is wrapped exactly once', () {
      final source = emitter.emit(
        durableSpec(
          identityFields: const <String>[],
          identityExpression: "<String, Object?>{'composite': input.refundId}",
        ),
      );

      expect(
        source,
        contains(
          "extractIdentity: (input) => <String, Object?>{'composite': input.refundId},",
        ),
      );
      expect(source, isNot(contains('(input) => (input) =>')));
    });

    test(
      'a phase executeExpression closure is emitted verbatim, never re-wrapped',
      () {
        final source = emitter.emit(durableSpec());

        // The expression is already the `(phaseInput, runtime) => Future` callback.
        // Wrapping it in another closure would make the phase return a function
        // rather than a Future<Result> (caught by the compiles-clean gate).
        expect(
          source,
          contains(
            'execute: (phaseInput, runtime) async => Result.ok(phaseInput),',
          ),
        );
      },
    );

    test('a phase executeExpression body is wrapped as an async two-parameter lambda', () {
      final source = emitter.emit(
        durableSpec(
          dependencies: const <UseCaseDependencySpec>[
            UseCaseDependencySpec(type: 'RefundLedger', name: 'ledger'),
          ],
          phases: const <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundRequest',
              outputType: 'RefundReceipt',
              executeExpression: 'ledger.post(phaseInput, runtime.context)',
            ),
          ],
        ),
      );

      expect(
        source,
        containsIgnoringWhitespace(
          'execute: (phaseInput, runtime) async =>\n'
          '              ledger.post(phaseInput, runtime.context),',
        ),
      );
    });

    test('phase wire codecs default to strict fromWire / toWire', () {
      final source = emitter.emit(durableSpec());

      expect(
        source,
        containsIgnoringWhitespace(
          'decodeInput: (wire) => RefundRequest.fromWire(\n'
          '          wire,\n'
          '          mode: ZorphyWireMode.strict,\n'
          '        ).getOrThrow(),',
        ),
      );
      expect(source, contains('encodeInput: (value) => value.toWire(),'));
      expect(
        source,
        containsIgnoringWhitespace(
          'decodeOutput: (wire) => RefundReceipt.fromWire(\n'
          '          wire,\n'
          '          mode: ZorphyWireMode.strict,\n'
          '        ).getOrThrow(),',
        ),
      );
      expect(source, contains('encodeOutput: (value) => value.toWire(),'));
      expect(
        source,
        contains('encodeInitialInput: (value) => value.toWire(),'),
      );
      expect(
        source,
        containsIgnoringWhitespace(
          'decodeFinalOutput: (wire) => RefundReceipt.fromWire(\n'
          '          wire,\n'
          '          mode: ZorphyWireMode.strict,\n'
          '        ).getOrThrow(),',
        ),
      );
      expect(
        source,
        containsIgnoringWhitespace(
          'decodeInitialInput: (wire) =>\n'
          '        RefundIntent.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow(),',
        ),
      );
      expect(source, isNot(contains('valueOrThrow')));
    });

    test('explicit codec overrides replace every default', () {
      final source = emitter.emit(
        UseCaseEmissionSpec(
          name: 'ProcessRefund',
          inputType: 'RefundIntent',
          outputType: 'RefundReceipt',
          isDurable: true,
          identityFields: const <String>['refundId'],
          decodeInitialInputExpression: 'RefundIntent.decode(wire)',
          encodeInitialInputExpression: 'input.wire',
          decodeFinalOutputExpression: 'RefundReceipt.decode(wire)',
          phases: const <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundRequest',
              outputType: 'RefundReceipt',
              decodeInputExpression: 'RefundRequest.decode(wire)',
              encodeInputExpression: 'value.wire',
              decodeOutputExpression: 'RefundReceipt.decode(wire)',
              encodeOutputExpression: 'value.wire',
              executeExpression: 'Result.ok(phaseInput)',
            ),
          ],
        ),
      );

      expect(
        source,
        contains('decodeInitialInput: (wire) => RefundIntent.decode(wire),'),
      );
      expect(source, contains('encodeInitialInput: (value) => input.wire,'));
      expect(
        source,
        contains('decodeFinalOutput: (wire) => RefundReceipt.decode(wire),'),
      );
      expect(
        source,
        contains('decodeInput: (wire) => RefundRequest.decode(wire),'),
      );
      expect(source, contains('encodeInput: (value) => value.wire,'));
      expect(
        source,
        contains('decodeOutput: (wire) => RefundReceipt.decode(wire),'),
      );
      expect(source, contains('encodeOutput: (value) => value.wire,'));
      expect(source, isNot(contains('ZorphyWireMode')));
    });

    test('dependencies become required named constructor parameters', () {
      final source = emitter.emit(
        durableSpec(
          dependencies: const <UseCaseDependencySpec>[
            UseCaseDependencySpec(
              type: 'PaymentGatewayService',
              name: 'gateway',
            ),
            UseCaseDependencySpec(type: 'RefundLedger', name: 'ledgers'),
          ],
        ),
      );

      expect(source, contains('final PaymentGatewayService gateway;'));
      expect(source, contains('final RefundLedger ledgers;'));
      expect(
        source,
        containsIgnoringWhitespace(
          'const ProcessRefundUseCase(\n'
          '    super.runner, {\n'
          '    required this.gateway,\n'
          '    required this.ledgers,\n'
          '  });',
        ),
      );
    });

    test('taskVersion and a custom registry helper name are honoured', () {
      final source = emitter.emit(
        UseCaseEmissionSpec(
          name: 'RefundPayment',
          inputType: 'RefundInput',
          outputType: 'RefundReceipt',
          isDurable: true,
          taskVersion: 3,
          registryHelperName: 'wireRefundTaskIntoRegistry',
          identityFields: const <String>['refundId'],
          phases: const <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundInput',
              outputType: 'RefundReceipt',
              executeExpression: 'Result.ok(phaseInput)',
            ),
          ],
        ),
      );

      expect(source, contains('final class RefundPaymentUseCase'));
      expect(source, contains('version: 3,'));
      expect(source, contains("name: 'RefundPayment',"));
      expect(source, contains('void wireRefundTaskIntoRegistry('));
      expect(source, isNot(contains('registerRefundPaymentDurableTask')));
    });

    test(
      'a durable name ending in UseCase resolves to the stripped task name',
      () {
        const spec = UseCaseEmissionSpec(
          name: 'ShipOrderUseCase',
          inputType: 'ShipOrderIntent',
          outputType: 'Shipment',
          isDurable: true,
          identityFields: <String>['orderId'],
          phases: <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'ship',
              inputType: 'ShipOrderIntent',
              outputType: 'Shipment',
              executeExpression: 'Result.ok(phaseInput)',
            ),
          ],
        );

        expect(spec.resolvedClassName, 'ShipOrderUseCase');
        expect(spec.resolvedTaskName, 'ShipOrder');
        expect(spec.resolvedRegistryHelperName, 'registerShipOrderDurableTask');
        expect(emitter.emit(spec), contains("name: 'ShipOrder',"));
      },
    );

    test(
      'a standard (non-durable) spec emits a ZfaUseCase with an execute body',
      () {
        final source = emitter.emit(
          const UseCaseEmissionSpec(
            name: 'GetProduct',
            inputType: 'GetProductIntent',
            outputType: 'Product',
            executeExpression: 'Product.empty',
          ),
        );

        expect(source, isNot(contains('ZfaDurableUseCase')));
        expect(source, isNot(contains('register')));
        expect(source, isNot(contains('zorphy_annotation')));
        expect(
          source,
          contains(
            'final class GetProductUseCase extends ZfaUseCase<GetProductIntent, Product> {',
          ),
        );
        // `call` is the kernel's fixed template (cancellation checkpoint +
        // `Result` wrapping) and is inherited, never overridden: the emitted
        // class implements `execute` only, returning the value or throwing a
        // typed `AppFailure`.
        expect(source, isNot(contains(' call(')));
        expect(source, isNot(contains('Result<')));
        expect(
          source,
          containsIgnoringWhitespace(
            '@override\n'
            '  Future<Product> execute(GetProductIntent input, ZfaContext context)\n'
            '  async {\n'
            '    return Product.empty;\n'
            '  }',
          ),
        );
      },
    );

    test('a standard spec emits its dependency fields and parameters', () {
      final source = emitter.emit(
        const UseCaseEmissionSpec(
          name: 'FetchOrder',
          inputType: 'FetchOrderInput',
          outputType: 'Order',
          dependencies: <UseCaseDependencySpec>[
            UseCaseDependencySpec(
              type: 'OrderRepository',
              name: 'orderRepository',
            ),
            UseCaseDependencySpec(type: 'AuditLogger', name: 'auditLogger'),
          ],
          executeExpression: 'orderRepository.findById(input.orderId, context)',
        ),
      );

      expect(source, contains('const FetchOrderUseCase({'));

      // `ZfaUseCase` has no fields to initialise, so the const constructor
      // forwards with an explicit `super()`.
      expect(
        source,
        containsIgnoringWhitespace(
          'const FetchOrderUseCase({\n'
          '    required this.orderRepository,\n'
          '    required this.auditLogger,\n'
          '  }) : super();',
        ),
      );
      expect(source, contains('required this.orderRepository,'));
      expect(source, contains('required this.auditLogger,'));
      expect(source, contains('final OrderRepository orderRepository;'));
      expect(source, contains('final AuditLogger auditLogger;'));
      expect(
        source,
        contains('orderRepository.findById(input.orderId, context);'),
      );
    });

    test('a name already ending in UseCase is not doubled', () {
      final source = emitter.emit(
        const UseCaseEmissionSpec(
          name: 'ShipOrderUseCase',
          inputType: 'ShipOrderIntent',
          outputType: 'Shipment',
          executeExpression: 'Result.ok(Shipment.empty)',
        ),
      );

      expect(source, contains('final class ShipOrderUseCase extends'));
      expect(source, isNot(contains('ShipOrderUseCaseUseCase')));
    });

    test('emission is byte-deterministic', () {
      expect(emitter.emit(durableSpec()), emitter.emit(durableSpec()));
    });

    test(
      'spec imports are de-duplicated and sorted after the core imports',
      () {
        final source = emitter.emit(
          durableSpec(
            identityFields: const <String>['refundId'],
            phases: const <DurablePhaseSpec>[
              DurablePhaseSpec(
                name: 'issue_refund',
                inputType: 'Map<String, Object?>',
                outputType: 'Map<String, Object?>',
                decodeInputExpression: 'wire',
                encodeInputExpression: 'value',
                decodeOutputExpression: 'wire',
                encodeOutputExpression: 'value',
                executeExpression: 'Result.ok(phaseInput)',
              ),
            ],
          ),
        );
        // Standard spec: the core import plus a spec import, repeated.
        final standard = emitter.emit(
          const UseCaseEmissionSpec(
            name: 'LookupAccount',
            inputType: 'LookupAccountInput',
            outputType: 'AccountSummary',
            imports: <String>['vm_models.dart', 'vm_models.dart'],
            executeExpression: 'Result.ok(AccountSummary.empty)',
          ),
        );

        // A durable-only file uses nothing from `runtime.dart` directly, so
        // the emitter omits it rather than shipping an unused import.
        expect(source, isNot(contains('zuraffa_core/runtime.dart')));
        expect(
          'package:zuraffa_core/runtime.dart'.allMatches(standard),
          hasLength(1),
        );
        expect('vm_models.dart'.allMatches(standard), hasLength(1));
        expect(
          standard,
          contains(
            "import 'package:zuraffa_core/runtime.dart';\n\n"
            "import 'vm_models.dart';",
          ),
        );
      },
    );

    test(
      'a rejected spec throws UseCaseEmissionException and emits nothing',
      () {
        expect(
          () => emitter.emit(
            durableSpec(
              identityFields: const <String>[],
              identityExpression:
                  "(input) => <String, Object?>{'t': DateTime.now()}",
            ),
          ),
          throwsA(
            isA<UseCaseEmissionException>()
                .having((e) => e.code, 'code', 'ZFA009')
                .having((e) => e.fixHint, 'fixHint', startsWith('--> fix:'))
                .having((e) => e.diagnostics, 'diagnostics', isNotEmpty)
                .having((e) => e.toString(), 'toString', contains('[ZFA009]')),
          ),
        );
        expect(
          () => emitter.buildLibrary(
            durableSpec(
              identityFields: const <String>[],
              identityExpression:
                  "(input) => <String, Object?>{'t': DateTime.now()}",
            ),
          ),
          throwsA(isA<UseCaseEmissionException>()),
        );
      },
    );

    test('UseCaseEmissionException refuses an empty diagnostic list', () {
      expect(
        () => UseCaseEmissionException(const <ProofDiagnostic>[]),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('UseCaseAstEmitter AST shape', () {
    test('a standard spec builds a pure code_builder Library AST', () {
      const spec = UseCaseEmissionSpec(
        name: 'FetchOrder',
        inputType: 'FetchOrderInput',
        outputType: 'Order',
        imports: <String>['../entities/order.dart'],
        dependencies: <UseCaseDependencySpec>[
          UseCaseDependencySpec(
            type: 'OrderRepository',
            name: 'orderRepository',
          ),
        ],
        executeExpression: 'orderRepository.findById(input.orderId, context)',
      );

      expect(spec.resolvedClassName, 'FetchOrderUseCase');
      expect(spec.resolvedTaskName, 'FetchOrder');

      final library = emitter.buildLibrary(spec);
      expect(library, isA<cb.Library>());
      expect(
        library.comments,
        contains('GENERATED BY zuraffa_codegen — DO NOT EDIT'),
      );

      final emittedClass = library.body.whereType<cb.Class>().single;
      expect(emittedClass.name, 'FetchOrderUseCase');
      expect(emittedClass.modifier, cb.ClassModifier.final$);
      expect(emittedClass.extend?.symbol, 'ZfaUseCase');
      expect(emittedClass.implements, isEmpty);
      expect(library.body.whereType<cb.Method>(), isEmpty);
      final execute = emittedClass.methods.single;
      expect(execute.name, 'execute');
      expect(execute.returns?.symbol, 'Future');
    });

    test('a durable spec builds one class and its registry helper', () {
      final library = emitter.buildLibrary(durableSpec());

      final classes = library.body.whereType<cb.Class>().toList();
      final functions = library.body.whereType<cb.Method>().toList();

      expect(classes, hasLength(1));
      expect(classes.single.name, 'ProcessRefundUseCase');
      expect(classes.single.extend?.symbol, 'ZfaDurableUseCase');
      expect(functions, hasLength(1));
      expect(functions.single.name, 'registerProcessRefundDurableTask');
      expect(functions.single.returns?.symbol, 'void');
      // The identity normalizer is a static member of the task class, never a
      // second top-level declaration: only the registry helper is library
      // scope.
      final identity = classes.single.methods.singleWhere(
        (method) => method.name == '_zfaIdentityWireValue',
      );
      expect(identity.static, isTrue);
    });

    test('every emitted library parses without diagnostics', () {
      for (final source in <String>[
        emitter.emit(durableSpec()),
        emitter.emit(
          durableSpec(
            identityFields: const <String>[],
            identityExpression: "<String, Object?>{'id': input.refundId}",
            dependencies: const <UseCaseDependencySpec>[
              UseCaseDependencySpec(type: 'RefundLedger', name: 'ledger'),
            ],
            phases: const <DurablePhaseSpec>[
              DurablePhaseSpec(
                name: 'issue_refund',
                inputType: 'RefundRequest',
                outputType: 'RefundReceipt',
                executeExpression: 'ledger.post(phaseInput, runtime.context)',
              ),
            ],
          ),
        ),
        emitter.emit(
          const UseCaseEmissionSpec(
            name: 'GetProduct',
            inputType: 'GetProductIntent',
            outputType: 'Product',
            executeExpression: 'Result.ok(Product.empty)',
          ),
        ),
      ]) {
        final parsed = parseString(content: source, throwIfDiagnostics: false);
        expect(
          parsed.errors,
          isEmpty,
          reason: 'emitted source must parse cleanly',
        );
        expect(source, isNot(contains('dynamic')));
        expect(source, isNot(contains('fromJson')));
        expect(source, isNot(contains('toJson')));
      }
    });

    test('the emitted durable declarations are one class and one function', () {
      final parsed = parseString(
        content: emitter.emit(durableSpec()),
        throwIfDiagnostics: false,
      );

      final classes = parsed.unit.declarations
          .whereType<ClassDeclaration>()
          .toList();
      expect(classes, hasLength(1));
      expect(
        parsed.unit.declarations.whereType<FunctionDeclaration>(),
        hasLength(1),
      );
      final identity = classes.single.body.members
          .whereType<MethodDeclaration>()
          .singleWhere(
            (method) => method.name.lexeme == '_zfaIdentityWireValue',
          );
      expect(identity.isStatic, isTrue);
    });
  });

  group('ZFA009 hygiene parity', () {
    test('emitter output passes every boundary rule', () {
      final source = emitter.emit(
        durableSpec(
          phases: const <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'Map<String, Object?>',
              outputType: 'Map<String, Object?>',
              decodeInputExpression: 'wire',
              encodeInputExpression: 'value',
              decodeOutputExpression: 'wire',
              encodeOutputExpression: 'value',
              executeExpression:
                  '(phaseInput, runtime) async => Result.ok(phaseInput)',
            ),
          ],
        ),
      );

      final violations = const BoundaryHygieneAuditor().auditSource(
        source: source,
        filePath: 'lib/application/process_refund_usecase.zfa.dart',
      );

      expect(
        violations,
        isEmpty,
        reason: 'generated durable use case must pass every boundary rule',
      );
    });

    test('a spec the auditor would reject as ZFA009 is refused before emission', () {
      // validate() and the auditor must agree, so a file that would fail
      // `zfa proof check --strict` is never produced in the first place.
      const auditor = BoundaryHygieneAuditor();
      for (final bad in <String>[
        "(input) => <String, Object?>{'id': input.id, 't': DateTime.now()}",
        "(input) => <String, Object?>{'id': input.id, 'n': Random().nextInt(9)}",
        "(input) => <String, Object?>{'id': input.id, 'k': const Uuid().v4()}",
      ]) {
        final diagnostics = emitter.validate(
          durableSpec(
            identityFields: const <String>[],
            identityExpression: bad,
          ),
        );
        expect(diagnostics, isNotEmpty, reason: 'validate missed: $bad');

        final source =
            'ZfaTask<Object?, Object?> f(dynamic input) => '
            'ZfaTask<Object?, Object?>(extractIdentity: $bad);';
        final audited = auditor.auditSource(
          source: source,
          filePath: 'lib/application/probe.dart',
        );
        expect(audited, isNotEmpty, reason: 'auditor missed: $bad');
      }
    });
  });

  group('emitted output compiles clean and runs against the real core API', () {
    test('emitted standard + durable use cases analyze clean and execute in an isolated VM', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'zfa_emitter_vm_runtime_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final standardSource = emitter.emit(
        const UseCaseEmissionSpec(
          name: 'LookupAccount',
          inputType: 'LookupAccountInput',
          outputType: 'AccountSummary',
          imports: <String>['vm_models.dart'],
          dependencies: <UseCaseDependencySpec>[
            UseCaseDependencySpec(
              type: 'AccountRepository',
              name: 'accountRepository',
            ),
          ],
          executeExpression:
              'accountRepository.fetchSummary(input.accountId, context)',
        ),
      );

      final durableSource = emitter.emit(
        const UseCaseEmissionSpec(
          name: 'TransferFunds',
          inputType: 'TransferInput',
          outputType: 'TransferReceipt',
          isDurable: true,
          imports: <String>['vm_models.dart'],
          dependencies: <UseCaseDependencySpec>[
            UseCaseDependencySpec(type: 'LedgerService', name: 'ledgerService'),
          ],
          identityFields: <String>['tenantId', 'transferId'],
          phases: <DurablePhaseSpec>[
            DurablePhaseSpec(
              name: 'debitSource',
              inputType: 'TransferInput',
              outputType: 'DebitHold',
              executeExpression:
                  'ledgerService.debit(phaseInput, runtime.context)',
            ),
            DurablePhaseSpec(
              name: 'creditDestination',
              inputType: 'DebitHold',
              outputType: 'TransferReceipt',
              executeExpression:
                  'ledgerService.credit(phaseInput, runtime.context)',
            ),
          ],
        ),
      );

      await File(p.join(tempDir.path, 'vm_models.dart'))
          .writeAsString(_vmRuntimeModelsSource);
      await File(p.join(tempDir.path, 'lookup_account_usecase.zfa.dart'))
          .writeAsString(standardSource);
      await File(p.join(tempDir.path, 'transfer_funds_usecase.zfa.dart'))
          .writeAsString(durableSource);
      await File(p.join(tempDir.path, 'vm_runtime_main.dart'))
          .writeAsString(_vmRuntimeHarnessSource);

      // Analyze with this package's resolved dependency set: the emitted
      // code is checked against the exact `zuraffa_core` the generator is
      // built against, which is what a consumer of the emitted code sees.
      await _materializePackageConfig(tempDir);
      final analyze = await Process.run(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
        tempDir.path,
      ], workingDirectory: tempDir.path);
      expect(
        analyze.exitCode,
        0,
        reason: 'emitted output does not analyze clean:\n${analyze.stdout}',
      );

      final receivePort = ReceivePort();
      final errorPort = ReceivePort();
      addTearDown(receivePort.close);
      addTearDown(errorPort.close);

      await Isolate.spawnUri(
        Uri.file(p.join(tempDir.path, 'vm_runtime_main.dart')),
        const <String>[],
        receivePort.sendPort,
        onError: errorPort.sendPort,
      );

      final rawOutcome = await Future.any<Object?>(<Future<Object?>>[
        receivePort.first,
        errorPort.first.then(
          (err) => throw StateError('Uncaught isolate error: $err'),
        ),
      ]);

      final report = (rawOutcome! as Map<Object?, Object?>)
          .cast<String, Object?>();
      expect(report['status'], 'OK');
      expect(report['accountOwner'], 'Ada Lovelace');
      // Task id is core's canonical form: `Name@v<version>#<canonical json>`.
      expect(
        report['registeredTaskId'],
        'TransferFunds@v1#{"tenantId":"ten-42","transferId":"tr-99"}',
      );
      expect(report['receiptId'], 'rcpt-hold-tr-99');
      // Per-step ledger counts, asserted inside the isolate and reported
      // back: first run, idempotent replay (no phase runs), a distinct
      // identity (both phases), and crash recovery (debit skipped, credit).
      expect(report['firstRunDebitCalls'], 1);
      expect(report['firstRunCreditCalls'], 1);
      expect(report['replayDebitCalls'], 1);
      expect(report['replayCreditCalls'], 1);
      expect(report['distinctDebitCalls'], 2);
      expect(report['distinctCreditCalls'], 2);
      expect(report['recoveryDebitCalls'], 2);
      expect(report['recoveryCreditCalls'], 3);
      expect(report['checkpointCount'], 2);
      expect(report['replayReceiptId'], 'rcpt-hold-tr-99');
      expect(report['recoveryStatus'], 'resumed');
    }, timeout: const Timeout(Duration(minutes: 5)));
  });

  group('zuraffa_codegen#2167 — dev.68+ durable imports and closure parsing', () {
    test(
      'a durable spec targeting dev.68+ imports the umbrella, not durable.dart',
      () {
        // zuraffa_codegen#2167: the emitter dropped the annotation import for
        // dev.68+ assuming durable.dart re-exports it, but durable.dart does
        // not — the emitted file had `undefined_identifier: ZorphyWireMode`.
        // The umbrella re-exports durable.dart AND the zorphy surface, so it is
        // the one import dev.68+ durable files need.
        final source = emitter.emit(
          UseCaseEmissionSpec(
            name: 'ProcessRefund',
            inputType: 'RefundIntent',
            outputType: 'RefundReceipt',
            isDurable: true,
            coreVersion: '8.0.0-dev.72',
            identityFields: const ['refundId'],
            phases: const [
              DurablePhaseSpec(
                name: 'issue_refund',
                inputType: 'RefundIntent',
                outputType: 'RefundReceipt',
                executeExpression: 'Result.ok(phaseInput)',
              ),
            ],
          ),
        );

        expect(
          source,
          contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
          reason: 'dev.68+ durable files import the umbrella barrel',
        );
        expect(
          source,
          isNot(contains("import 'package:zuraffa_core/durable.dart';")),
          reason: 'the umbrella replaces the narrower durable.dart barrel',
        );
        // identityWireValue is threaded the core version, so the helper's
        // ZorphyWireEncodable reference resolves through the umbrella too.
        expect(source, contains('ZorphyWireEncodable'));
      },
    );

    test('a dev.68+ guarded durable use case analyzes clean against the real kernel', () async {
      final tempDir = Directory.systemTemp.createTempSync('zfa_dev72_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final source = emitter.emit(
        UseCaseEmissionSpec(
          name: 'ProcessRefund',
          inputType: 'RefundIntent',
          outputType: 'RefundReceipt',
          isDurable: true,
          coreVersion: '8.0.0-dev.72',
          imports: const <String>['models.dart'],
          dependencies: const <UseCaseDependencySpec>[
            UseCaseDependencySpec(type: 'RefundLedger', name: 'ledger'),
            UseCaseDependencySpec(type: 'ZfaWalJournal', name: '_wal'),
            UseCaseDependencySpec(
              type: 'ZfaIdempotencyStore',
              name: '_idempotency',
            ),
          ],
          identityFields: const ['refundId'],
          phases: const [
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundIntent',
              outputType: 'RefundReceipt',
              executeExpression: 'ledger.debit(phaseInput, runtime.context)',
            ),
          ],
          durableGuard: const UseCaseDurableGuardSpec(
            replayPolicy: UseCaseReplayPolicy.safe,
          ),
        ),
      );
      File(p.join(tempDir.path, 'models.dart'))
          .writeAsStringSync(_dev72ModelsSource);
      File(p.join(tempDir.path, 'process_refund_usecase.zfa.dart'))
          .writeAsStringSync(source);
      await _materializePackageConfig(tempDir);

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
        '--fatal-infos',
        tempDir.path,
      ], workingDirectory: tempDir.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'dev.68+ emitted durable use case does not analyze clean:\n'
            '${analyze.stdout}',
      );
    });

    test('an identityExpression map body with an inner lambda is wrapped once', () {
      // zuraffa_codegen#2167: `.contains('=>')` mistook the inner lambda for a
      // top-level closure, so the map body was emitted verbatim (with `input`
      // unbound) instead of wrapped as `(input) => ...`.
      final source = emitter.emit(
        durableSpec(
          identityFields: const <String>[],
          identityExpression:
              "<String, Object?>{'k': (x) => x, 'id': input.refundId}",
        ),
      );

      final squeeze = source.replaceAll(RegExp(r'\s+'), '');
      expect(
        squeeze,
        contains("(input)=><String,Object?>{'k':(x)=>x,'id':input.refundId"),
        reason: 'the map body is wrapped once as a closure',
      );
      expect(squeeze, isNot(contains('(input)=>(input)=>')));
    });
  });
}

/// Writes this package's resolved `package_config.json` into [sandbox] as
/// `<sandbox>/.dart_tool/package_config.json`, so the analyzer and the VM
/// resolve `zuraffa_core` (and every other dependency) exactly the way this
/// generator resolves it.
///
/// Package root URIs are rewritten to absolute `file:` URIs, because the
/// config no longer sits beside the sandbox's own `lib/`. Entries for this
/// package itself and for relative-rooted dev entries are dropped — the
/// sandbox is not inside a pub workspace, so a relative `rootUri` would
/// dangle and the analyzer would refuse the whole config.
Future<void> _materializePackageConfig(Directory sandbox) async {
  final file = File('.dart_tool/package_config.json');
  if (!file.existsSync()) {
    throw StateError(
      '.dart_tool/package_config.json is missing -- run `dart pub get` first',
    );
  }
  final decoded = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  final packages = (decoded['packages'] as List<Object?>)
      .whereType<Map<String, Object?>>()
      .toList();
  final generatorUri = Uri.base.resolve('.dart_tool/package_config.json');
  final rewritten = <Map<String, Object?>>[];
  for (final package in packages) {
    final rootUri = package['rootUri'] as String?;
    if (rootUri == null) continue;
    final resolved = generatorUri.resolve(rootUri);
    final root = Directory.fromUri(resolved);
    if (!root.existsSync()) continue;
    rewritten.add(<String, Object?>{
      ...package,
      'rootUri': resolved.toString(),
    });
  }
  final out = File(p.join(sandbox.path, '.dart_tool', 'package_config.json'));
  await out.parent.create(recursive: true);
  await out.writeAsString(
    jsonEncode(<String, Object?>{'configVersion': 2, 'packages': rewritten}),
  );
}

String _squash(String source) => source.replaceAll(RegExp(r'\s+'), ' ');

/// Whitespace-resilient `contains`: the formatter owns line breaks and
/// indentation, so a content assertion compares with runs of whitespace
/// collapsed (byte-identical output is pinned by the determinism test).
Matcher containsIgnoringWhitespace(String expected) => predicate<String>(
  (source) => _squash(source).contains(_squash(expected)),
  'contains (ignoring whitespace) ${expected.replaceAll('\n', ' ')}',
);

/// Stub models for the dev.68+ compiles-clean test: the phase input/output
/// plus the ledger the guarded phase calls. The kernel-side types
/// (`ZfaWalJournal`, `ZfaIdempotencyStore`, `ZfaReplayPolicy`, …) come from
/// the real `zuraffa_core` the temp package resolves.
const String _dev72ModelsSource = r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class RefundIntent implements ZorphyIntentBase, ZorphyIntentDigestible {
  final String refundId;

  const RefundIntent(this.refundId);

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'refundId': refundId};

  String intentDigest() =>
      ZorphyIntentDigest.compute('RefundIntent', toWire());

  static ZorphyBoundaryResult<RefundIntent> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    final refundId = wire['refundId'];
    if (refundId is! String) {
      return BoundaryErr<RefundIntent>(
        targetType: 'RefundIntent',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<RefundIntent>(RefundIntent(refundId));
  }
}

final class RefundReceipt {
  final String receiptId;

  const RefundReceipt(this.receiptId);

  Map<String, Object?> toWire() => <String, Object?>{'receiptId': receiptId};

  static ZorphyBoundaryResult<RefundReceipt> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    final receiptId = wire['receiptId'];
    if (receiptId is! String) {
      return BoundaryErr<RefundReceipt>(
        targetType: 'RefundReceipt',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<RefundReceipt>(RefundReceipt(receiptId));
  }
}

abstract interface class RefundLedger {
  Future<Result<RefundReceipt, AppFailure>> debit(
    RefundIntent intent,
    ZfaContext context,
  );
}
''';

const String _vmRuntimeModelsSource = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';

/// A test-only value intent standing in for a generated `@ZorphyIntent` leaf:
/// [ZorphyIntentBase] is a bare marker interface, so no codegen is needed.
final class LookupAccountInput implements ZorphyIntentBase, ZorphyIntentDigestible {
  final String accountId;

  const LookupAccountInput(this.accountId);

  // `zorphy_annotation` 3.7.0 puts the wire encoder on the archetype base (with
  // the recursion policy a generic hop forwards) and gives every intent a
  // canonical digest over its own name and payload.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'accountId': accountId};

  String intentDigest() =>
      ZorphyIntentDigest.compute('LookupAccountInput', toWire());
}

final class AccountSummary {
  final String accountId;
  final String ownerName;

  const AccountSummary({required this.accountId, required this.ownerName});
}

abstract interface class AccountRepository {
  Future<AccountSummary> fetchSummary(String accountId, ZfaContext context);
}

final class TransferInput implements ZorphyIntentBase, ZorphyIntentDigestible {
  final String tenantId;
  final String transferId;
  final int amountCents;

  const TransferInput({
    required this.tenantId,
    required this.transferId,
    required this.amountCents,
  });

  static ZorphyBoundaryResult<TransferInput> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    final tenantId = wire['tenantId'];
    final transferId = wire['transferId'];
    final amountCents = wire['amountCents'];
    if (tenantId is! String || transferId is! String || amountCents is! int) {
      return BoundaryErr<TransferInput>(
        targetType: 'TransferInput',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/transferId',
            expected: 'String',
            actual: transferId.toString(),
            code: 'invalid_transfer_input',
          ),
        ],
      );
    }
    return BoundaryOk<TransferInput>(
      TransferInput(
        tenantId: tenantId,
        transferId: transferId,
        amountCents: amountCents,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{
        'tenantId': tenantId,
        'transferId': transferId,
        'amountCents': amountCents,
      };

  String intentDigest() =>
      ZorphyIntentDigest.compute('TransferInput', toWire());
}

final class DebitHold {
  final String holdId;

  const DebitHold(this.holdId);

  static ZorphyBoundaryResult<DebitHold> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    final holdId = wire['holdId'];
    if (holdId is! String) {
      return BoundaryErr<DebitHold>(
        targetType: 'DebitHold',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/holdId',
            expected: 'String',
            actual: holdId.toString(),
            code: 'invalid_debit_hold',
          ),
        ],
      );
    }
    return BoundaryOk<DebitHold>(DebitHold(holdId));
  }

  Map<String, Object?> toWire() => <String, Object?>{'holdId': holdId};
}

final class TransferReceipt {
  final String receiptId;
  final String holdId;

  const TransferReceipt({required this.receiptId, required this.holdId});

  static ZorphyBoundaryResult<TransferReceipt> fromWire(
    Map<String, Object?> wire, {
    ZorphyWireMode mode = ZorphyWireMode.strict,
  }) {
    final receiptId = wire['receiptId'];
    final holdId = wire['holdId'];
    if (receiptId is! String || holdId is! String) {
      return BoundaryErr<TransferReceipt>(
        targetType: 'TransferReceipt',
        violations: <FieldViolation>[
          FieldViolation(
            path: '/receiptId',
            expected: 'String',
            actual: receiptId.toString(),
            code: 'invalid_transfer_receipt',
          ),
        ],
      );
    }
    return BoundaryOk<TransferReceipt>(
      TransferReceipt(receiptId: receiptId, holdId: holdId),
    );
  }

  Map<String, Object?> toWire() => <String, Object?>{
    'receiptId': receiptId,
    'holdId': holdId,
  };
}

abstract interface class LedgerService {
  Future<Result<DebitHold, AppFailure>> debit(
    TransferInput input,
    ZfaContext context,
  );

  Future<Result<TransferReceipt, AppFailure>> credit(
    DebitHold hold,
    ZfaContext context,
  );
}
''';

const String _vmRuntimeHarnessSource = r'''
import 'dart:isolate';

import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'lookup_account_usecase.zfa.dart';
import 'transfer_funds_usecase.zfa.dart';
import 'vm_models.dart';

final class _FakeAccountRepository implements AccountRepository {
  @override
  Future<AccountSummary> fetchSummary(String accountId, ZfaContext context) async =>
      AccountSummary(accountId: accountId, ownerName: 'Ada Lovelace');
}

final class _CountingLedgerService implements LedgerService {
  int debitCalls = 0;
  int creditCalls = 0;

  @override
  Future<Result<DebitHold, AppFailure>> debit(
    TransferInput input,
    ZfaContext context,
  ) async {
    debitCalls++;
    return Result.ok(DebitHold('hold-${input.transferId}'));
  }

  @override
  Future<Result<TransferReceipt, AppFailure>> credit(
    DebitHold hold,
    ZfaContext context,
  ) async {
    creditCalls++;
    return Result.ok(
      TransferReceipt(receiptId: 'rcpt-${hold.holdId}', holdId: hold.holdId),
    );
  }
}

void _assert(bool condition, String message) {
  if (!condition) {
    throw StateError('VM runtime assertion failed: $message');
  }
}

Future<void> main(List<String> args, SendPort replyPort) async {
  final ctx = ZfaContext.root(traceId: 'trace-emitter-vm-1');

  // 1. Emitted standard ZfaUseCase: `call` is inherited from the kernel base
  //    class; the emitted class contributes only `execute`.
  final lookupUseCase = LookupAccountUseCase(
    accountRepository: _FakeAccountRepository(),
  );
  final accountResult = await lookupUseCase(
    const LookupAccountInput('acct-1'),
    ctx,
  );
  _assert(accountResult.isOk, 'expected standard use case to succeed');

  // 2. Emitted durable ZfaDurableUseCase + registerTransferFundsDurableTask.
  final storage = InMemoryTaskStorage();
  final registry = ZfaTaskRegistry();
  final runner = ZfaTaskRunner(
    storage: storage,
    registry: registry,
    ownerId: 'usecase-emitter-proof',
  );
  final ledger = _CountingLedgerService();

  final transferUseCase = TransferFundsUseCase(
    runner,
    ledgerService: ledger,
  );
  registerTransferFundsDurableTask(registry, transferUseCase);

  final transferResult = await transferUseCase(
    const TransferInput(
      tenantId: 'ten-42',
      transferId: 'tr-99',
      amountCents: 5000,
    ),
    ctx,
  );
  _assert(transferResult.isOk, 'expected durable task to complete');
  _assert(ledger.debitCalls == 1, 'expected debit phase to run once');
  _assert(ledger.creditCalls == 1, 'expected credit phase to run once');
  final firstRunDebitCalls = ledger.debitCalls;
  final firstRunCreditCalls = ledger.creditCalls;

  final taskId =
      'TransferFunds@v1#{"tenantId":"ten-42","transferId":"tr-99"}';
  final record = await storage.loadTask(taskId);
  _assert(record != null, 'expected the completed task record to persist');
  _assert(
    record!.status == ZfaTaskStatus.completed,
    'expected persisted status completed',
  );
  _assert(
    record.initialWireInput['amountCents'] == 5000,
    'expected initial input persisted through the emitted encoder',
  );

  final checkpoints = await storage.loadCheckpoints(taskId);
  _assert(checkpoints.length == 2, 'expected 2 persisted checkpoints');
  for (final checkpoint in checkpoints) {
    _assert(
      checkpoint.status == ZfaCheckpointStatus.committed,
      'expected committed checkpoints, got ${checkpoint.status}',
    );
    _assert(
      checkpoint.wireOutput != null,
      'expected committed checkpoints to carry wireOutput',
    );
  }

  // Same identity => the runner replays the committed outcome without
  // executing a single phase: the phase counters must not move.
  final replay = await transferUseCase(
    const TransferInput(
      tenantId: 'ten-42',
      transferId: 'tr-99',
      amountCents: 5000,
    ),
    ctx,
  );
  _assert(replay.isOk, 'expected idempotent replay to succeed');
  _assert(
    ledger.debitCalls == 1 && ledger.creditCalls == 1,
    'expected zero phase executions on idempotent replay, '
        'got debit=${ledger.debitCalls} credit=${ledger.creditCalls}',
  );
  final replayDebitCalls = ledger.debitCalls;
  final replayCreditCalls = ledger.creditCalls;

  // Distinct identity => a genuinely new task: both phases execute again.
  final second = await transferUseCase(
    const TransferInput(
      tenantId: 'ten-42',
      transferId: 'tr-100',
      amountCents: 100,
    ),
    ctx,
  );
  _assert(second.isOk, 'expected a distinct identity to run as a new task');
  _assert(
    ledger.debitCalls == 2 && ledger.creditCalls == 2,
    'expected phases to run for the distinct identity',
  );
  final distinctDebitCalls = ledger.debitCalls;
  final distinctCreditCalls = ledger.creditCalls;

  // A fresh runner over the same storage resumes an interrupted task through
  // the registry hydrator the emitted helper registered.
  final interruptedId =
      'TransferFunds@v1#{"tenantId":"ten-42","transferId":"tr-int"}';
  await storage.upsertTask(
    ZfaTaskRecord.fromTrusted(
      taskId: interruptedId,
      taskName: 'TransferFunds',
      taskVersion: 1,
      status: ZfaTaskStatus.running,
      initialWireInput: const <String, Object?>{
        'tenantId': 'ten-42',
        'transferId': 'tr-int',
        'amountCents': 7,
      },
      ownerId: 'interrupted-run',
      leaseExpiresAtMillis: 0,
      attemptCount: 0,
      createdAtMillis: 0,
      updatedAtMillis: 0,
    ),
  );
  // The debit phase had committed before the crash.
  await storage.saveCheckpoint(
    ZfaTaskCheckpoint.fromTrusted(
      taskId: interruptedId,
      taskName: 'TransferFunds',
      taskVersion: 1,
      phaseName: 'debitSource',
      phaseIndex: 0,
      status: ZfaCheckpointStatus.committed,
      wireInput: const <String, Object?>{
        'tenantId': 'ten-42',
        'transferId': 'tr-int',
        'amountCents': 7,
      },
      wireOutput: const <String, Object?>{'holdId': 'hold-tr-int'},
    ),
    ownerId: 'interrupted-run',
  );
  final recovery = await runner.resumeAll(ctx);
  _assert(
    recovery.any((outcome) => outcome.taskId == interruptedId && outcome.result.isOk),
    'expected the registered hydrator to resume the interrupted task',
  );
  _assert(
    ledger.debitCalls == 2 && ledger.creditCalls == 3,
    'expected recovery to skip the committed debit phase and run only credit, '
        'got debit=${ledger.debitCalls} credit=${ledger.creditCalls}',
  );
  final recoveryDebitCalls = ledger.debitCalls;
  final recoveryCreditCalls = ledger.creditCalls;

  replyPort.send(<String, Object?>{
    'status': 'OK',
    'accountOwner': accountResult.valueOrNull!.ownerName,
    'registeredTaskId': taskId,
    'receiptId': transferResult.valueOrNull!.receiptId,
    'firstRunDebitCalls': firstRunDebitCalls,
    'firstRunCreditCalls': firstRunCreditCalls,
    'replayDebitCalls': replayDebitCalls,
    'replayCreditCalls': replayCreditCalls,
    'distinctDebitCalls': distinctDebitCalls,
    'distinctCreditCalls': distinctCreditCalls,
    'recoveryDebitCalls': recoveryDebitCalls,
    'recoveryCreditCalls': recoveryCreditCalls,
    'checkpointCount': checkpoints.length,
    'replayReceiptId': replay.valueOrNull!.receiptId,
    'recoveryStatus': recovery.any(
      (outcome) => outcome.taskId == interruptedId && outcome.result.isOk,
    )
        ? 'resumed'
        : 'failed',
  });
}
''';
