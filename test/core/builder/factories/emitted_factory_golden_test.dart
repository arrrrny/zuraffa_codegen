import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/service_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';

/// Golden pins for the use-case and service emitters (review finding on #55).
///
/// The per-factory tests only `contains(...)`-match fragments, so a body that
/// references non-existent members (`intent.toEntity()`, `.current(...)`) or an
/// `async` modifier on a non-`Future` return still passed green. These goldens
/// pin the exact emitted bytes, so any regression in the body shape fails here.
/// The structural compiles-clean gate lives in
/// `test/plugins/emitted_dart_validity_test.dart`.
String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('UseCaseFactory golden emission', () {
    test('a use case emits a compiling async stub body', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class AddToCart extends UseCase<AddToCartIntent, Cart> {
  AddToCart(this._cartRepository);

  final CartRepository _cartRepository;

  @override
  Future<Result<Cart, AppFailure>> execute(
    AddToCartIntent intent,
    ZfaContext ctx,
  ) async {
    ctx.throwIfCancelled();
    throw UnimplementedError('wire the use case body');
  }
}
''');
    });

    test(
      'a watch use case emits a non-async signal execute and a read stub',
      () {
        final out = emit(
          UseCaseFactory.useCase(
            name: 'WatchCart',
            outputType: 'Cart',
            intentType: 'WatchCartIntent',
            kind: UseCaseKind.watch,
            dependencies: const [],
          ),
        );
        expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class WatchCart extends WatchUseCase<WatchCartIntent, Cart> {
  WatchCart();

  @override
  Result<Cart, AppFailure> read(WatchCartIntent intent, ZfaContext ctx) {
    ctx.throwIfCancelled();
    throw UnimplementedError('wire the use case body');
  }

  @override
  ZfaReadonlySignal<Cart> execute(WatchCartIntent intent, ZfaContext ctx) {
    ctx.throwIfCancelled();
    throw UnimplementedError('wire the use case body');
  }
}
''');
      },
    );
  });

  group('ServiceFactory golden emission', () {
    test('a provider maps future and stream errors into AppFailure', () {
      final out = emit(
        ServiceFactory.provider('Camera', 'Camera', [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
          ServiceMethodSpec(
            name: 'observe',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.stream,
          ),
        ]),
      );
      expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class CameraCameraProvider implements CameraService {
  CameraCameraProvider(this.backend);

  final CameraBackend backend;

  @override
  Future<Result<Photo, AppFailure>> capture(
    String photoId,
    ZfaContext ctx,
  ) async {
    ctx.throwIfCancelled();
    try {
      final value = await backend.capture(photoId);
      return Result.success(value);
    } on Object catch (error, stackTrace) {
      return Result.failure(_failure(error, stackTrace));
    }
  }

  @override
  Stream<Result<Photo, AppFailure>> observe(String photoId, ZfaContext ctx) {
    ctx.throwIfCancelled();
    try {
      return backend.observe(photoId);
    } on Object catch (error, stackTrace) {
      return Stream.error(_failure(error, stackTrace));
    }
  }

  AppFailure _failure(Object error, StackTrace stackTrace) {
    return AppFailure.from(error, stackTrace);
  }
}
''');
    });
  });
}
