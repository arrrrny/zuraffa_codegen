import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/testing_factory.dart';

import 'testing_factory_support.dart';

/// The four fault-injecting storage decorators [TestingFactory] emits, in
/// emission order: task, journal, outbox, idempotency.
const _storageArtifacts = <String>[
  'fault_injecting_task_storage',
  'fault_injecting_journal_storage',
  'fault_injecting_outbox_storage',
  'fault_injecting_idempotency_storage',
];

/// The emitted content with every whitespace run collapsed, so assertions key
/// on the emitted statements and not on the formatter's indentation.
String _flatten(String content) => content.replaceAll(RegExp(r'\s+'), ' ');

void main() {
  group('TestingFactory faults part', () {
    test('emits the fault-injecting data source decorator', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final source = ops.singleWhere(
        (o) => o.path.endsWith('fault_injecting_datasource.dart'),
      );
      final storage = ops.singleWhere(
        (o) => o.path.endsWith('fault_injecting_task_storage.dart'),
      );

      expect(source.content, contains('class FaultInjectingDataSource'));
      expect(source.content, contains('faultableOps'));
      expect(storage.content, contains('hangUntil'));
      expect(storage.content, contains('faultLog'));
    });

    test('hangUntil logs <op>:hang and returns null in the signal branch of '
        'every FaultInjecting*Storage decorator', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      for (final name in _storageArtifacts) {
        final content = ops
            .singleWhere((o) => o.path.endsWith('$name.dart'))
            .content!;
        // The signal branch must await the signal, log `:hang` and return
        // null — it must not fall through to the `:delay` log.
        expect(
          _flatten(content),
          contains(
            r"if (fault.signal != null) { await fault.signal!; _faultLog.add('${op.name}:hang'); return null; }",
          ),
          reason:
              '$name: hangUntil must log :hang and return null in the '
              'signal branch',
        );
      }
    });

    test('delay, tornWrite and fail still log their own tokens', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      final content = ops
          .singleWhere(
            (o) => o.path.endsWith('fault_injecting_task_storage.dart'),
          )
          .content!;
      final flattened = _flatten(content);
      expect(flattened, contains(r"_faultLog.add('${op.name}:delay');"));
      expect(flattened, contains(r"_faultLog.add('${op.name}:tornWrite');"));
      expect(flattened, contains(r"_faultLog.add('${op.name}:fail');"));
    });

    test('every FaultInjecting*Storage decorator emits resetFaults that clears '
        'the queued faults and resets calls/faultLog', () {
      final ops = const TestingFactory().emit(
        spec: testingSpec(),
        coreVersion: '8.0.0-dev.34',
      );
      for (final name in _storageArtifacts) {
        final flattened = _flatten(
          ops.singleWhere((o) => o.path.endsWith('$name.dart')).content!,
        );
        expect(
          flattened,
          contains('void resetFaults() {'),
          reason: '$name must emit a resetFaults method',
        );
        expect(
          flattened,
          contains('_faults.clear()'),
          reason: '$name resetFaults must clear the pending fault queues',
        );
        expect(
          flattened,
          contains('_calls.clear()'),
          reason: '$name resetFaults must reset the calls counter',
        );
        expect(
          flattened,
          contains('_faultLog.clear()'),
          reason: '$name resetFaults must reset the faultLog counter',
        );
      }
    });
  });
}
