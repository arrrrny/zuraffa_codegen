import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/bootstrap_ast_emitter.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/bootstrap_specs.dart';

/// Pairing test for `bootstrap_ast_class_building.dart` (AGENTS.md rule 11):
/// the `_buildClass` / `_openMethod` section moved here from
/// `bootstrap_ast_emitter.dart` by the #2558 module-size decomposition, and
/// is still exercised through `BootstrapAstEmitter.emit`.
void main() {
  test(
    'emits a bootstrap whose class body and open() come from the split part',
    () {
      final code = const BootstrapAstEmitter().emit(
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
      expect(code, contains('final class AppBootstrap'));
      // `_buildClass` emitted the class + its constructor/fields.
      expect(code, contains('final ZfaTaskRegistry registry;'));
      // `_openMethod` emitted the static open entry point.
      expect(code, contains('static Future<AppBootstrap> open('));
    },
  );
}
