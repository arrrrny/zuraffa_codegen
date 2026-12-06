import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';

String emit(Method method) => CodeBuilderFactory.emit(
  Class(
    (b) => b
      ..name = 'Contract'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(method),
  ),
);

void main() {
  group('ServicePatterns — pure-Dart capability method signatures', () {
    final capture = ServiceMethodSpec(
      name: 'capture',
      inputs: [const PatternField(name: 'photoId', type: 'String')],
      outputType: 'Photo',
      kind: ServiceReturnKind.future,
    );

    test('a future method returns Future<Result<O, AppFailure>>', () {
      final out = emit(ServicePatterns.method(capture));
      expect(out, contains('Future<Result<Photo, AppFailure>> capture('));
      expect(out, contains('String photoId'));
      expect(out, contains('ZfaContext ctx'));
    });

    test('a stream method returns Stream<Result<O, AppFailure>>', () {
      final spec = ServiceMethodSpec(
        name: 'observe',
        inputs: const [],
        outputType: 'Photo',
        kind: ServiceReturnKind.stream,
      );
      final out = emit(ServicePatterns.method(spec));
      expect(out, contains('Stream<Result<Photo, AppFailure>> observe('));
      expect(out, contains('ZfaContext ctx'));
    });

    test('returnType maps each kind to its wrapper', () {
      final future = ServicePatterns.returnType(
        'Photo',
        ServiceReturnKind.future,
      ) as TypeReference;
      expect(future.symbol, 'Future');
      final stream = ServicePatterns.returnType(
        'Photo',
        ServiceReturnKind.stream,
      ) as TypeReference;
      expect(stream.symbol, 'Stream');
    });

    test('the context parameter is always last', () {
      final method = ServicePatterns.method(capture);
      expect(method.requiredParameters.last.name, 'ctx');
    });

    test('multiple typed inputs are preserved in order', () {
      final spec = ServiceMethodSpec(
        name: 'sync',
        inputs: const [
          PatternField(name: 'userId', type: 'String'),
          PatternField(name: 'count', type: 'int'),
        ],
        outputType: 'void',
        kind: ServiceReturnKind.future,
      );
      final method = ServicePatterns.method(spec);
      expect(method.requiredParameters.map((p) => p.name), [
        'userId',
        'count',
        'ctx',
      ]);
    });
  });
}
