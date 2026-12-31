part of 'bootstrap_ast_emitter.dart';

extension _BootstrapAstLifecycleEmitters on BootstrapAstEmitter {
  /// `resumeAll(ZfaContext)`: crash recovery, one [ZfaTaskResumeOutcome] per
  /// interrupted task.
  ///
  /// Takes the caller's [ZfaContext] rather than minting a root one, so the
  /// recovery sweep is cancelled, traced and clocked like any other dispatch
  /// (Q26: a single aborted task never aborts startup).
  Method _resumeAllMethod() => Method((m) {
    m
      ..name = 'resumeAll'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..body = refer('runner')
          .property('resumeAll')
          .call(<Expression>[refer('context')])
          .returned
          .statement;
  });

  /// `resumeDue(ZfaContext, {ZfaPool? pool})`: the scheduled half of recovery,
  /// beside [resumeAll].
  ///
  /// A waiting task resumes only when its retry is due, and [pool] bounds how
  /// many resume at once: the same pool the application already sweeps with,
  /// so a retry storm cannot outgrow the concurrency budget.
  Method _resumeDueMethod() => Method((m) {
    m
      ..name = 'resumeDue'
      ..returns = refer('Future<List<ZfaTaskResumeOutcome>>')
      ..requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'context'
            ..type = refer('ZfaContext');
        }),
      )
      ..optionalParameters.add(
        Parameter((p) {
          p
            ..name = 'pool'
            ..named = true
            ..type = refer('ZfaPool?');
        }),
      )
      ..body = refer('runner')
          .property('resumeDue')
          .call(
            <Expression>[refer('context')],
            <String, Expression>{'pool': refer('pool')},
          )
          .returned
          .statement;
  });

  /// `close()`: releases the storage handle. The in-memory backend holds
  /// nothing, so it closes to a no-op.
  Method _closeMethod(bool takesFile) => Method((m) {
    m
      ..name = 'close'
      ..annotations.add(refer('override'))
      ..returns = refer('Future<void>')
      ..modifier = MethodModifier.async;
    if (!takesFile) {
      m.body = const Code('');
      return;
    }
    m.body = refer('storage')
        .property('close')
        .call(const <Expression>[])
        .returned
        .statement;
  });
}

extension _OpenMethod on dynamic {
  /// `static Future<T> open(...)`: the one way a bootstrap is built.
  ///
  /// Mirrors the storage backends' own `open` seam. A file-backed backend
  /// requires the `File` it persists to; the in-memory backend opens nothing.
  ///
  /// [ownerId] is the identity the bootstrap's durable seams lease under.
  /// The host supplies it when a stable replica identity matters (a crashed
  /// process's successor resumes inside the old lease only when it presents
  /// the same owner); it defaults to this process's `pid`, never to a
  /// per-operation trace id.
  ///
  /// Every registered task is a required FACTORY `UseCase Function(ZfaTaskRunner
  /// runner)`. The bootstrap mints the runner first and builds each use case on
  /// it, so a direct call and the crash-recovery sweep share one storage; a use
  /// case bound to some other runner could not be expressed here.
  Method _openMethod(
    String className,
    String storageClassName,
    bool takesFile,
    List<
      ({
        String taskName,
        String useCaseType,
        String helper,
        String param,
        String factory,
      })
    >
    tasks,
  ) => Method((m) {
    m
      ..name = 'open'
      ..static = true
      ..returns = refer('Future<$className>')
      ..modifier = MethodModifier.async;
    if (takesFile) {
      m.requiredParameters.add(
        Parameter((p) {
          p
            ..name = 'file'
            ..type = refer('File');
        }),
      );
    }
    m.optionalParameters.addAll([
      Parameter((p) {
        p
          ..name = 'ownerId'
          ..type = refer('String?')
          ..named = true;
      }),
      for (final task in tasks)
        Parameter((p) {
          p
            ..name = task.factory
            ..type = FunctionType(
              (f) => f
                ..returnType = refer(task.useCaseType)
                ..requiredParameters.add(refer('ZfaTaskRunner')),
            )
            ..named = true
            ..required = true;
        }),
      Parameter((p) {
        p
          ..name = 'registerTasks'
          ..type = refer('bool')
          ..named = true
          ..defaultTo = const Code('true');
      }),
    ]);
    final storageExpression = takesFile
        ? refer(storageClassName).property('open').call([refer('file')])
        : refer(storageClassName).call(const <Expression>[]);
    // Everything below the storage open runs after the single-owner lock is
    // taken, so a failure there must release it before the error escapes.
    final postOpen = <Code>[
      // ONE owner identity for the process (#347): the runner leases tasks
      // under it, and any other lease-holding seam of this bootstrap reads
      // the same string. A private `IdempotencyOwnerService` implementation
      // emitted here was a `ZFA002` finding (arrrrny/zuraffa_codegen#1179).
      declareFinal('owner')
          .assign(
            refer('ownerId').ifNullThen(
              refer('pid').property('toString').call(const <Expression>[]),
            ),
          )
          .statement,
      // The registry and the runner are minted here, once, so every use
      // case is built on — and every registration lands on — this pair.
      declareFinal('registry')
          .assign(refer('ZfaTaskRegistry').call(const <Expression>[]))
          .statement,
      declareFinal('runner')
          .assign(
            refer('ZfaTaskRunner')
                .call(const <Expression>[], <String, Expression>{
                  'storage': refer('storage'),
                  'registry': refer('registry'),
                  'ownerId': refer('owner'),
                }),
          )
          .statement,
      // Each use case is constructed ON the bootstrap's runner, so a direct
      // call and the recovery sweep write to and read from one storage.
      for (final task in tasks)
        declareFinal(task.param)
            .assign(refer(task.factory).call([refer('runner')]))
            .statement,
      refer(className)
          .property('_')
          .call(
            <Expression>[
              refer('storage'),
              refer('registry'),
              refer('runner'),
              for (final task in tasks) refer(task.param),
            ],
            <String, Expression>{'registerTasks': refer('registerTasks')},
          )
          .returned
          .statement,
    ];
    m.body = Block((body) {
      body.statements.addAll([
        declareFinal('storage').assign(storageExpression.awaited).statement,
        // The storage open sits OUTSIDE the guard: a failure while opening
        // has no lock to release. When a file is involved, every step that
        // can throw after the open — the factory builds and the bootstrap
        // construction, whose registerTasks body registers the tasks — is
        // wrapped so it closes the storage and rethrows, never leaking the
        // lock. The in-memory backend has no file lock, so it stays
        // unguarded (unchanged).
        if (takesFile)
          Try((t) {
            t.body = Block((b) => b.statements.addAll(postOpen));
            t.catches.add(
              Catch(
                (c) => c
                  ..on = refer('Object')
                  ..body = Block(
                    (b) => b.statements.addAll([
                      const Code('await storage.close();'),
                      const Code('rethrow;'),
                    ]),
                  ),
              ),
            );
          }),
        if (!takesFile) ...postOpen,
      ]);
    });
  });
}
