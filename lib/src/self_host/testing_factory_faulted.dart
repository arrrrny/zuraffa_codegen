part of 'testing_factory.dart';

extension _TestingFactoryFaulted on TestingFactory {
  Method _faultedMethod(_PortSpec spec, _PortMethod method) {
    final call = 'delegate.${method.name}(${method.callArgs})';
    final take =
        'final fault = await _take(${spec.opEnum}.${method.name});\n'
        'if (fault != null) {\n'
        '  if (fault.torn) {\n'
        '    await $call;\n'
        '    throw AppFailure.storage(\n'
        "      message: 'torn write on ${method.name}',\n"
        "      code: 'storage.torn_write',\n"
        '    );\n'
        '  }\n'
        '  throw fault.failure!;\n'
        '}';
    final forward = method.returnType == 'Future<void>'
        ? 'await $call;'
        : 'return $call;';
    return Method(
      (m) => m
        ..name = method.name
        ..returns = refer(method.returnType)
        ..annotations.add(refer('override'))
        ..modifier = MethodModifier.async
        ..requiredParameters.addAll([
          for (final param in method.params)
            if (!param.named) _portParam(param),
        ])
        ..optionalParameters.addAll([
          for (final param in method.params)
            if (param.named) _portParam(param),
        ])
        ..body = Code('$take\n$forward'),
    );
  }

  /// One parameter of a decorated port method.
  Parameter _portParam(_PortParam param) => Parameter(
    (p) => p
      ..name = param.name
      ..type = refer(param.type)
      ..named = param.named
      ..required = param.required,
  );

  /// The lease stealer: re-owns or expires a durable task's lease.
  Class _leaseStealerClass() => Class(
    (b) => b
      ..name = 'LeaseStealer'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Takes a durable task\'s lease away from its current owner.',
        '///',
        '/// [expire] lapses the lease at the clock\'s instant so a new owner can',
        '/// acquire it; [reown] hands it to [newOwnerId], so the previous',
        '/// owner\'s next renewal answers `leaseSuperseded`; [acquire] does the',
        '/// same through a competing [ZfaTaskRunner], which is the mid-phase',
        '/// steal: the superseded owner\'s checkpoint write is owner-fenced and',
        '/// rejected while the new owner completes.',
      ])
      ..fields.addAll([
        cb.Field(
          (f) => f
            ..name = 'storage'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaTaskStorage'),
        ),
        cb.Field(
          (f) => f
            ..name = 'clock'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaClock'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'storage'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'expire'
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..docs.add('/// Lapses [taskId]\'s lease at the current instant.')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'taskId'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final record = await storage.loadTask(taskId);\n'
              'if (record == null) return false;\n'
              'await storage.upsertTask(\n'
              '  record.copyWith(leaseExpiresAtMillis: clock.nowMillis),\n'
              ');\n'
              'return true;',
            ),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'reown'
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Re-owns [taskId] for [newOwnerId], expiring the previous '
              'lease first.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'taskId'
                  ..type = refer('String'),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'newOwnerId'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'leaseDuration'
                  ..named = true
                  ..type = refer('Duration')
                  ..defaultTo = Code('const Duration(minutes: 1)'),
              ),
            ])
            ..body = Code(
              'final record = await storage.loadTask(taskId);\n'
              'if (record == null) return false;\n'
              'final now = clock.nowMillis;\n'
              'await storage.upsertTask(\n'
              '  record.copyWith(leaseExpiresAtMillis: now),\n'
              ');\n'
              'return storage.tryAcquire(\n'
              '  record.copyWith(\n'
              '    ownerId: newOwnerId,\n'
              '    leaseExpiresAtMillis: now + leaseDuration.inMilliseconds,\n'
              '    status: ZfaTaskStatus.running,\n'
              '  ),\n'
              '  nowMillis: now,\n'
              ');',
            ),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'runnerFor'
            ..returns = refer('ZfaTaskRunner')
            ..docs.add(
              '/// A runner owning [ownerId] over [storage], for a mid-phase '
              'steal.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'ownerId'
                  ..type = refer('String'),
              ),
            )
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'leaseDuration'
                  ..named = true
                  ..type = refer('Duration')
                  ..defaultTo = Code('const Duration(seconds: 1)'),
              ),
            )
            ..body = Code(
              'return ZfaTaskRunner(\n'
              '  storage: storage,\n'
              '  ownerId: ownerId,\n'
              '  leaseDuration: leaseDuration,\n'
              ');',
            ),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'acquire'
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..docs.addAll([
              '/// Steals [taskId] for [newOwnerId] through a competing',
              '/// [ZfaTaskRunner]: the previous lease is lapsed, the runner',
              '/// acquires it, and the superseded owner\'s next checkpoint write',
              '/// is owner-fenced and rejected.',
            ])
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'taskId'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'newOwnerId'
                  ..type = refer('String'),
              ),
            ])
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'leaseDuration'
                  ..named = true
                  ..type = refer('Duration')
                  ..defaultTo = Code('const Duration(seconds: 1)'),
              ),
            )
            ..body = Code(
              'final record = await storage.loadTask(taskId);\n'
              'if (record == null) return false;\n'
              'final now = clock.nowMillis;\n'
              'await storage.upsertTask(\n'
              '  record.copyWith(leaseExpiresAtMillis: now),\n'
              ');\n'
              'final runner = runnerFor(\n'
              '  newOwnerId,\n'
              '  leaseDuration: leaseDuration,\n'
              ');\n'
              'return storage.tryAcquire(\n'
              '  record.copyWith(\n'
              '    ownerId: runner.ownerId,\n'
              '    leaseExpiresAtMillis:\n'
              '        now + runner.leaseDuration.inMilliseconds,\n'
              '    status: ZfaTaskStatus.running,\n'
              '  ),\n'
              '  nowMillis: now,\n'
              ');',
            ),
        ),
      ),
  );

  /// The refresh-cycle proof harness under a virtual clock.
}
