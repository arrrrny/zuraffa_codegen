import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';

/// The readers/helpers companion: it pins the contract of the helpers moved
/// out of `DurableDdaPlugin`'s main extension into this library — the
/// idempotency-key validation, the result/child type extraction, and the
/// scalar and symbol coercions — through the plugin's public emit surface.
String emit(String source) {
  final node = const AstScanner()
      .scan(source, origin: 'lib/src/domain/tasks/batch.dart')
      .single;
  return CodeBuilderFactory.emit(
    Library((library) => library.body.addAll(DurableDdaPlugin().emitAll(node))),
  );
}

void main() {
  group('idempotencyKey validation (_validateIdempotencyKey)', () {
    test(
      'accepts an expression over the phase scope and emits it verbatim',
      () {
        const source = '''
@ZfaDurableTask(name: 'CommitBatch', identity: [#batchId])
class CommitBatch {
  @ZfaPhase(
    name: 'commit',
    idempotent: true,
    idempotencyKey: "runtime.idempotencyKey('commit')",
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    CommitInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
        expect(
          emit(source),
          contains("requestId: runtime.idempotencyKey('commit')"),
        );
      },
    );

    test('accepts a phase-input reference', () {
      const source = '''
@ZfaDurableTask(name: 'CommitBatch', identity: [#batchId])
class CommitBatch {
  @ZfaPhase(
    name: 'commit',
    idempotent: true,
    idempotencyKey: "stepInput.batchId",
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    CommitInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      expect(emit(source), contains('requestId: stepInput.batchId'));
    });

    test('refuses an out-of-scope identifier', () {
      const source = '''
@ZfaDurableTask(name: 'CommitBatch', identity: [#batchId])
class CommitBatch {
  @ZfaPhase(
    name: 'commit',
    idempotent: true,
    idempotencyKey: "phaseInput.batchId",
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    CommitInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('phaseInput'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('stepInput'),
              ),
        ),
      );
    });

    test('refuses a template that is not one expression', () {
      const source = '''
@ZfaDurableTask(name: 'CommitBatch', identity: [#batchId])
class CommitBatch {
  @ZfaPhase(
    name: 'commit',
    idempotent: true,
    idempotencyKey: "stepInput.",
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    CommitInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('idempotencyKey'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('runtime.idempotencyKey'),
              ),
        ),
      );
    });
  });

  group('concurrency and partialFailures coercion', () {
    test('rejects a non-positive concurrency', () {
      const source = '''
@ZfaDurableTask(name: 'ZeroConc', identity: [#id])
class ZeroConc {
  @ZfaPhase(name: 'run', concurrency: 0)
  Future<Result<RunInput, AppFailure>> run(
    RunInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('concurrency'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('concurrency'),
              ),
        ),
      );
    });

    test('rejects a non-bool partialFailures', () {
      const source = '''
@ZfaDurableTask(name: 'BadPartialFlag', identity: [#id])
class BadPartialFlag {
  @ZfaPhase(name: 'fanOut', children: [#childTasks], partialFailures: 'yes')
  Future<Result<FanOutSummary, AppFailure>> fanOut(
    FanOutInput input,
    Map<String, ChildOutput> committed,
    Map<String, AppFailure> failed,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Map<String, ZfaTask<ChildInput, ChildOutput>> childTasks(
    FanOutInput input,
  ) => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('partialFailures'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('partialFailures'),
              ),
        ),
      );
    });

    test('accepts bounded concurrency and partialFailures on a fan-out', () {
      const source = '''
@ZfaDurableTask(name: 'BulkFanOut', identity: [#id])
class BulkFanOut {
  @ZfaPhase(
    name: 'fanOut',
    children: [#childTasks],
    concurrency: 3,
    partialFailures: true,
  )
  Future<Result<FanOutSummary, AppFailure>> fanOut(
    FanOutInput input,
    Map<String, ChildOutput> committed,
    Map<String, AppFailure> failed,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Map<String, ZfaTask<ChildInput, ChildOutput>> childTasks(
    FanOutInput input,
  ) => throw UnimplementedError();
}
''';
      final emitted = emit(source);
      expect(emitted, contains('final pool = ZfaPool(3);'));
      expect(emitted, contains('final failed = <String, AppFailure>{};'));
    });
  });

  group('result and child type extraction', () {
    test('rejects a phase that does not return a Result', () {
      const source = '''
@ZfaDurableTask(name: 'NoResult', identity: [#id])
class NoResult {
  @ZfaPhase(name: 'run')
  Future<String> run(RunInput input, ZfaPhaseRuntime runtime) async => '';
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('not a Result'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('wire-encodable output'),
              ),
        ),
      );
    });

    test('rejects a child-map method that is not a ZfaTask map', () {
      const source = '''
@ZfaDurableTask(name: 'BadChildMap', identity: [#id])
class BadChildMap {
  @ZfaPhase(name: 'fanOut', children: [#childTasks])
  Future<Result<FanOutSummary, AppFailure>> fanOut(
    FanOutInput input,
    Map<String, ChildOutput> committed,
    Map<String, AppFailure> failed,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Map<String, ZfaTask<ChildInput>> childTasks(FanOutInput input) => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('child-map value'),
              )
              .having(
                (error) => error.message,
                'message',
                contains('is not a ZfaTask<ChildInput, ChildOutput>'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains(
                  'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
                ),
              ),
        ),
      );
    });

    test('rejects a child map whose value is not a ZfaTask at all', () {
      const source = '''
@ZfaDurableTask(name: 'BadChildMap2', identity: [#id])
class BadChildMap2 {
  @ZfaPhase(name: 'fanOut', children: [#childTasks])
  Future<Result<FanOutSummary, AppFailure>> fanOut(
    FanOutInput input,
    Map<String, ChildOutput> committed,
    Map<String, AppFailure> failed,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Map<String, String> childTasks(FanOutInput input) => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('child-map method returns'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains(
                  'return Map<String, ZfaTask<ChildInput, ChildOutput>>',
                ),
              ),
        ),
      );
    });
  });

  group('idempotencyKey whitespace (_validateIdempotencyKey)', () {
    test('refuses a whitespace-only idempotencyKey', () {
      // A template that trims to empty is blank, not a valid expression:
      // it must be refused like the empty string, not silently accepted
      // (issue #2056).
      const source = '''
@ZfaDurableTask(name: 'CommitBatch', identity: [#batchId])
class CommitBatch {
  @ZfaPhase(
    name: 'commit',
    idempotent: true,
    idempotencyKey: "   ",
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    CommitInput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';
      expect(
        () => emit(source),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('idempotencyKey'),
          ),
        ),
        reason: 'a whitespace-only idempotencyKey is blank and must be refused',
      );
    });
  });
}
