import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/service_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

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

    test(
      'provider checks cancellation before doing work as a value, not a throw',
      () {
        final out = emit(
          ServiceFactory.provider('AvFoundation', 'Camera', methods),
        );
        // The cancellation checkpoint is the value form: it answers
        // Result.err(abort) instead of throwing ZfaContextAbortedException out
        // of Future<Result> (zuraffa_codegen#2153).
        expect(out, contains('final abort = ctx.abortFailure'));
        expect(out, contains('return Result.err(abort)'));
        expect(out, isNot(contains('throwIfCancelled')));
      },
    );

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

    test('the stream provider path bridges the backend stream and yields Result.err', () {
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
      // An async* bridge over the backend stream: a backend throw is caught
      // and yielded as Result.err(_failure(...)), never a thrown Stream.error.
      expect(out, contains('async*'));
      expect(out, isNot(contains('Stream.error')));
      expect(out, contains('yield Result.err(_failure(error, stackTrace))'));
    });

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

  group('issue 2153 — cancellation as Result, stream bridge, header/imports, bool rejection', () {
    ServiceMethodSpec boolMethod() => ServiceMethodSpec(
      name: 'setEnabled',
      inputs: [const PatternField(name: 'enabled', type: 'bool')],
      outputType: 'Photo',
      kind: ServiceReturnKind.future,
    );

    test('a stream provider bridges the backend stream and yields Result.err, never Stream.error', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', [
          ServiceMethodSpec(
            name: 'observe',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.stream,
          ),
        ]),
      );
      // The stream is an async* bridge over the backend stream, not a throwing
      // Stream.error.
      expect(out, contains('async*'));
      expect(out, isNot(contains('Stream.error')));
      // Abort is checked as a value before the listen and per item.
      expect(out, contains('ctx.abortFailure'));
      expect(out, contains('final itemAbort = ctx.abortFailure'));
      // A backend throw is caught and yielded as Result.err(_failure(...)).
      expect(out, contains('yield Result.err(_failure(error, stackTrace))'));
      // Per-item abort yields Result.err(abort) and returns, cancelling the
      // backend subscription instead of leaving it open on a done context.
      expect(out, contains('yield Result.err(itemAbort)'));
    });

    test('a future provider returns Result.err(abort) instead of throwing throwIfCancelled', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
        ]),
      );
      expect(out, contains('final abort = ctx.abortFailure'));
      expect(out, contains('return Result.err(abort)'));
      // The synchronous throwIfCancelled leak out of Future<Result> is gone.
      expect(out, isNot(contains('throwIfCancelled')));
      // Negative control: the happy path still returns Result.ok and maps
      // exceptions through _failure/AppFailure.from.
      expect(out, contains('return Result.ok(value)'));
      expect(out, contains('AppFailure.from(error, stackTrace)'));
    });

    test('a provider with no methods omits the dead _failure mapper', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', const []),
      );
      expect(out, isNot(contains('_failure')));
    });

    test('a bool input is rejected with ZfaMisuseError (ZFA007)', () {
      expect(
        () => ServiceFactory.provider('AvFoundation', 'Camera', [boolMethod()]),
        throwsA(isA<ZfaMisuseError>()),
      );
      expect(
        () => ServiceFactory.serviceInterface('Camera', [boolMethod()]),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('the emitted provider carries the generated header and imports the service', () {
      final out = emit(
        ServiceFactory.provider('AvFoundation', 'Camera', [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
        ]),
      );
      expect(out, contains('GENERATED BY zuraffa_codegen — DO NOT EDIT'));
      // The provider imports its capability service (deterministic path) and
      // the core barrel the Result/AppFailure/ZfaContext types come from.
      expect(
        out,
        contains("import '../../domain/services/camera_service.dart';"),
      );
      expect(out, contains("import 'package:zuraffa_core/zuraffa_core.dart';"));
    });

    test('the emitted service interface carries the generated header', () {
      final out = emit(
        ServiceFactory.serviceInterface('Camera', [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
        ]),
      );
      expect(out, contains('GENERATED BY zuraffa_codegen — DO NOT EDIT'));
    });
  });
}
