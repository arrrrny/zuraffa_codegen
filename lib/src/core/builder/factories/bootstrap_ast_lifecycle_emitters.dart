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

  /// The process-scoped owner the bootstrap's durable seams lease under
  /// (#347).
  ///
  /// One kernel port, one instance, one `ownerId`: the host supplies the
  /// identity through `open`; without one the process id stands in, so two
  /// processes never share an owner and a crashed process's successor can
  /// resume inside the old lease by presenting the same id.
  Class _processOwnerClass() => Class((c) {
    c
      ..docs.add('/// The identity this process leases durable work under.')
      ..name = '_ProcessOwner'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('IdempotencyOwnerService'))
      ..constructors.add(
        Constructor((constructor) {
          constructor
            ..constant = true
            ..requiredParameters.add(
              Parameter((parameter) {
                parameter
                  ..name = 'ownerId'
                  ..toThis = true;
              }),
            );
        }),
      )
      ..fields.add(
        Field((field) {
          field
            ..name = 'ownerId'
            ..annotations.add(refer('override'))
            ..modifier = FieldModifier.final$
            ..type = refer('String');
        }),
      );
  });
}
