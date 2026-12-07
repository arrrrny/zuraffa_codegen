import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/service_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('ServiceFactory — capability axis (Service -> Provider)', () {
    final methods = [
      ServiceMethodSpec(
        name: 'capture',
        inputs: [const PatternField(name: 'photoId', type: 'String')],
        outputType: 'Photo',
        kind: ServiceReturnKind.future,
      ),
    ];

    test('serviceInterface is a pure abstract interface of the capability', () {
      final out = emit(ServiceFactory.serviceInterface('Camera', methods));
      expect(out, contains('abstract interface class CameraService'));
      expect(out, contains('Future<Result<Photo, AppFailure>> capture('));
      // No Flutter or vendor SDK import leaks into the service.
      expect(out, isNot(contains('package:flutter/')));
    });

    test('provider is a final class implementing the capability service', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', methods),
      );
      expect(
        out,
        contains(
          'final class AvFoundationCameraProvider implements CameraService',
        ),
      );
      expect(out, isNot(contains('Impl')));
    });

    test('provider checks cancellation before doing work', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', methods),
      );
      expect(out, contains('ctx.throwIfCancelled()'));
    });

    test('provider injects a final backend seam and runs async', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', methods),
      );
      expect(out, contains('final AvFoundationBackend backend'));
      expect(out, contains('this.backend'));
      expect(out, contains('async'));
    });

    test('provider maps SDK exceptions into AppFailure variants', () {
      final out = emit(
        ServiceFactory.provider('RevenueCat', 'Payment', methods),
      );
      expect(out, contains('AppFailure.from(error, stackTrace)'));
    });

    test(
      'the stream provider path also funnels SDK exceptions into AppFailure',
      () {
        final streamMethods = [
          ServiceMethodSpec(
            name: 'observe',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.stream,
          ),
        ];
        final out = emit(
          ServiceFactory.provider('AvFoundation', 'Camera', streamMethods),
        );
        expect(out, contains('Stream.error(_failure(error, stackTrace))'));
      },
    );

    test('a second provider does not change the service file', () {
      final first = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', methods),
      );
      final second = emit(
        ServiceFactory.provider('CameraX', 'Camera', methods),
      );
      expect(first, isNot(equals(second)));
      // Both implement the same unchanged capability contract.
      expect(first, contains('implements CameraService'));
      expect(second, contains('implements CameraService'));
    });

    test('forwards every input as a comma-space separated call argument', () {
      // `callArgs` joins the input names with `', '`. A separator mutant
      // (`', '` -> `',')` only shows up once a method takes more than one
      // input: with a single input there is nothing to join.
      final multi = [
        ServiceMethodSpec(
          name: 'capture',
          inputs: [
            const PatternField(name: 'photoId', type: 'String'),
            const PatternField(name: 'albumId', type: 'String'),
          ],
          outputType: 'Photo',
          kind: ServiceReturnKind.future,
        ),
      ];
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', multi),
      );
      expect(out, contains('backend.capture(photoId, albumId)'));
      // The emitted call is formatted, so the separator itself is asserted on
      // the seam rather than on `dart_style`'s normalized output.
      expect(
        ServiceFactory.callArguments(multi.single),
        equals('photoId, albumId'),
      );
    });

    test('emission is deterministic', () {
      String make() =>
          emit(ServiceFactory.provider('AvFoundation', 'Camera', methods));
      expect(make(), equals(make()));
    });
  });
}
