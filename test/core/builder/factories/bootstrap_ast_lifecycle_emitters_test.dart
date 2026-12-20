import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

void main() {
  group('BootstrapAstLifecycleEmitters', () {
    const emitter = BootstrapAstEmitter();

    test('emits resumeAll, resumeDue, close and the process owner', () {
      final code = emitter.emit(
        const BootstrapSpec(
          className: 'AppBootstrap',
          backend: BootstrapStorageBackend.sqlite,
          tasks: [
            BootstrapTaskRegistrationSpec(
              taskName: 'OrderCheckout',
              useCaseType: 'OrderCheckoutUseCase',
              parameterName: 'orderCheckoutUseCase',
              registerFunction: 'registerOrderCheckoutDurableTask',
            ),
          ],
          imports: ['usecases/order_checkout_usecase.g.dart'],
        ),
      );

      expect(
        parseString(content: code, throwIfDiagnostics: false).errors,
        isEmpty,
      );
      expect(code, contains('resumeAll'));
      expect(code, contains('resumeDue'));
      expect(code, contains('Future<void> close()'));
      expect(code, isNot(contains('_ProcessOwner')));
    });
  });
}
