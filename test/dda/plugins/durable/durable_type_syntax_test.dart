import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_type_syntax.dart';

/// The type-syntax helpers the durable plugin splits type arguments with, and
/// the declared-task model its first/last phase types project.
void main() {
  group('typeArguments', () {
    test('returns the first balanced argument list', () {
      expect(
        typeArguments('Future<Result<Out, AppFailure>>', 'Future'.length),
        'Result<Out, AppFailure>',
      );
    });

    test('is not fooled by nested angle brackets', () {
      expect(
        typeArguments('Map<String, ZfaTask<In, Out>>', 'Map'.length),
        'String, ZfaTask<In, Out>',
      );
    });

    test('throws on unbalanced input instead of reading past the end', () {
      expect(
        () => typeArguments('Result<Out', 'Result'.length),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('splitTopLevel', () {
    test('splits on top-level commas only', () {
      expect(splitTopLevel('String, ZfaTask<In, Out>, () => void'), [
        'String',
        ' ZfaTask<In, Out>',
        ' () => void',
      ]);
    });

    test('keeps a single argument whole', () {
      expect(splitTopLevel('Only'), ['Only']);
    });
  });

  group('DeclaredTask', () {
    DurablePhase phase(String name, String input, String output) =>
        DurablePhase(
          name: name,
          inputType: input,
          outputType: output,
          serviceField: 'task',
          executeMethod: name,
        );

    test('inputType is the first phase input, outputType the last output', () {
      final task = DeclaredTask(
        name: 'Checkout',
        version: 1,
        identityFields: const ['orderId'],
        phases: [
          phase('reserve', 'Order', 'Reservation'),
          phase('pay', 'Reservation', 'Receipt'),
        ],
      );
      expect(task.inputType, 'Order');
      expect(task.outputType, 'Receipt');
    });
  });
}
