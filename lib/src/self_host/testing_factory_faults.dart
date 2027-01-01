part of 'testing_factory.dart';

extension _TestingFactoryFaults on TestingFactory {
  Method _faultableOpsGetter(String doc) => Method(
    (m) => m
      ..name = 'faultableOps'
      ..type = MethodType.getter
      ..returns = refer('List<ZfaStoreOp>')
      ..docs.add('/// $doc')
      ..body = refer('ZfaStoreOp').property('values').code,
  );

  /// The fault-injecting storage decorator spec for [artifact], if it is one.
  _PortSpec? _portSpec(TestingArtifact artifact) {
    for (final spec in _portSpecs) {
      if (spec.artifact == artifact) return spec;
    }
    return null;
  }

  /// The operation enum a fault-injecting storage decorator arms faults on.
  Enum _storageOpEnum(_PortSpec spec) => Enum(
    (e) => e
      ..name = spec.opEnum
      ..docs.add(
        '/// The [${spec.portType}] operations a fault can be armed for.',
      )
      ..values.addAll([
        for (final method in spec.methods)
          EnumValue((v) => v..name = method.name),
      ]),
  );

  /// The private fault model every decorator file carries.
  ///
  /// Each emitted decorator is its own library, so the private name never
  /// clashes across files.
  Class _armedFaultClass() => Class(
    (b) => b
      ..name = '_ArmedFault'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One queued fault: a failure, a delay, a hang or a torn write.',
      )
      ..fields.addAll([
        cb.Field(
          (f) => f
            ..name = 'failure'
            ..modifier = FieldModifier.final$
            ..type = refer('AppFailure?'),
        ),
        cb.Field(
          (f) => f
            ..name = 'delay'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration?'),
        ),
        cb.Field(
          (f) => f
            ..name = 'signal'
            ..modifier = FieldModifier.final$
            ..type = refer('Future<void>?'),
        ),
        cb.Field(
          (f) => f
            ..name = 'torn'
            ..modifier = FieldModifier.final$
            ..type = refer('bool'),
        ),
      ])
      ..constructors.addAll([
        Constructor(
          (c) => c
            ..constant = true
            ..name = 'failure'
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'failure'
                  ..toThis = true,
              ),
            )
            ..initializers.addAll([
              refer('delay').assign(literalNull).code,
              refer('signal').assign(literalNull).code,
              refer('torn').assign(literalFalse).code,
            ]),
        ),
        Constructor(
          (c) => c
            ..constant = true
            ..name = 'delay'
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'delay'
                  ..toThis = true,
              ),
            )
            ..initializers.addAll([
              refer('failure').assign(literalNull).code,
              refer('signal').assign(literalNull).code,
              refer('torn').assign(literalFalse).code,
            ]),
        ),
        Constructor(
          (c) => c
            ..constant = true
            ..name = 'hang'
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'signal'
                  ..toThis = true,
              ),
            )
            ..initializers.addAll([
              refer('failure').assign(literalNull).code,
              refer('delay').assign(literalNull).code,
              refer('torn').assign(literalFalse).code,
            ]),
        ),
        Constructor(
          (c) => c
            ..constant = true
            ..name = 'torn'
            ..initializers.addAll([
              refer('failure').assign(literalNull).code,
              refer('delay').assign(literalNull).code,
              refer('signal').assign(literalNull).code,
              refer('torn').assign(literalTrue).code,
            ]),
        ),
      ]),
  );

  /// A storage decorator surfacing queued faults as typed failures.
  Class _faultInjectingStorageClass(_PortSpec spec) => Class(
    (b) => b
      ..name = spec.className
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// A [${spec.portType}] that surfaces queued faults as typed',
        '/// [AppFailure]s.',
        '///',
        '/// [fail] arms a failure for the next calls of its operation, [delay]',
        '/// holds the next call, [hangUntil] parks it on a signal and',
        '/// [tornWrite] forwards the next call and then fails it. Every call is',
        '/// recorded in [calls], and every fault that fired in [faultLog], so a',
        '/// test asserts the exact call sequence.',
      ])
      ..implements.add(refer(spec.portType))
      ..fields.addAll([
        cb.Field(
          (f) => f
            ..name = 'delegate'
            ..modifier = FieldModifier.final$
            ..type = refer(spec.portType),
        ),
        cb.Field(
          (f) => f
            ..name = '_faults'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<${spec.opEnum}, List<_ArmedFault>>')
            ..assignment = Code('<${spec.opEnum}, List<_ArmedFault>>{}'),
        ),
        cb.Field(
          (f) => f
            ..name = '_calls'
            ..modifier = FieldModifier.final$
            ..type = refer('List<${spec.opEnum}>')
            ..assignment = Code('<${spec.opEnum}>[]'),
        ),
        cb.Field(
          (f) => f
            ..name = '_faultLog'
            ..modifier = FieldModifier.final$
            ..type = refer('List<String>')
            ..assignment = Code('<String>[]'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'delegate'
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll([
        _callsGetter(spec),
        _faultLogGetter(),
        _injectMethod(spec),
        _failMethod(spec),
        _delayMethod(spec),
        _hangMethod(spec),
        _tornWriteMethod(spec),
        _queuedFaultsMethod(spec),
        _resetFaultsMethod(),
        _takeMethod(spec),
        for (final method in spec.methods) _faultedMethod(spec, method),
      ]),
  );

  /// The recorded call sequence.
  Method _callsGetter(_PortSpec spec) => Method(
    (m) => m
      ..name = 'calls'
      ..type = MethodType.getter
      ..returns = refer('List<${spec.opEnum}>')
      ..docs.add(
        '/// The operations that reached this decorator, in call order.',
      )
      ..body = Code('return List<${spec.opEnum}>.unmodifiable(_calls);'),
  );

  /// The recorded fault sequence.
  Method _faultLogGetter() => Method(
    (m) => m
      ..name = 'faultLog'
      ..type = MethodType.getter
      ..returns = refer('List<String>')
      ..docs.add(
        '/// The faults that fired, in order, as `<op>:<kind>` tokens.',
      )
      ..body = Code('return List<String>.unmodifiable(_faultLog);'),
  );

  /// Arms one fault for the next [op] call.
  Method _injectMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'inject'
      ..returns = refer('void')
      ..docs.add('/// Queues [failure] for the next [op] call.')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
        Parameter(
          (p) => p
            ..name = 'failure'
            ..type = refer('AppFailure'),
        ),
      ])
      ..body = refer('_faults')
          .property('putIfAbsent')
          .call([
            refer('op'),
            Method(
              (m) => m
                ..lambda = true
                ..body = literalList([], refer('_ArmedFault')).code,
            ).closure,
          ])
          .property('add')
          .call([
            refer('_ArmedFault').property('failure').call([refer('failure')]),
          ])
          .statement,
  );

  /// Arms [times] failures for the next calls of [op].
  Method _failMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'fail'
      ..returns = refer('void')
      ..docs.add('/// Queues [failure] for the next [times] calls of [op].')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
      )
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'times'
            ..named = true
            ..type = refer('int')
            ..defaultTo = literalNum(1).code,
        ),
        Parameter(
          (p) => p
            ..name = 'failure'
            ..named = true
            ..required = true
            ..type = refer('AppFailure'),
        ),
      ])
      ..body = Block.of([
        Conditional(
          (b) => b
            ..branches.add(
              Branch(
                (br) => br
                  ..condition = Condition.expression(
                    refer('times').lessThan(literalNum(1)),
                  )
                  ..body = refer('ArgumentError')
                      .property('value')
                      .call([
                        refer('times'),
                        literalString('times'),
                        literalString('must be positive'),
                      ])
                      .thrown
                      .statement,
              ),
            ),
        ),
        declareFinal('queue')
            .assign(
              refer('_faults').property('putIfAbsent').call([
                refer('op'),
                Method(
                  (m) => m
                    ..lambda = true
                    ..body = literalList([], refer('_ArmedFault')).code,
                ).closure,
              ]),
            )
            .statement,
        ForLoop(
          (f) => f
            ..initialize = declareVar('i').assign(literalNum(0))
            ..condition = refer('i').lessThan(refer('times'))
            ..advance = refer('i').operatorUnaryPostfixIncrement()
            ..body = refer('queue').property('add').call([
              refer('_ArmedFault').property('failure').call([refer('failure')]),
            ]).statement,
        ),
      ]),
  );

  /// Delays the next call of [op].
  Method _delayMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'delay'
      ..returns = refer('void')
      ..docs.add('/// Delays the next call of [op] by [by].')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
        Parameter(
          (p) => p
            ..name = 'by'
            ..type = refer('Duration'),
        ),
      ])
      ..body = refer('_faults')
          .property('putIfAbsent')
          .call([
            refer('op'),
            Method(
              (m) => m
                ..lambda = true
                ..body = literalList([], refer('_ArmedFault')).code,
            ).closure,
          ])
          .property('add')
          .call([
            refer('_ArmedFault').property('delay').call([refer('by')]),
          ])
          .statement,
  );

  /// Hangs the next call of [op] until [signal] completes.
  Method _hangMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'hangUntil'
      ..returns = refer('void')
      ..docs.add('/// Hangs the next call of [op] until [signal] completes.')
      ..requiredParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
        Parameter(
          (p) => p
            ..name = 'signal'
            ..type = refer('Future<void>'),
        ),
      ])
      ..body = refer('_faults')
          .property('putIfAbsent')
          .call([
            refer('op'),
            Method(
              (m) => m
                ..lambda = true
                ..body = literalList([], refer('_ArmedFault')).code,
            ).closure,
          ])
          .property('add')
          .call([
            refer('_ArmedFault').property('hang').call([refer('signal')]),
          ])
          .statement,
  );

  /// Forwards the next call of [op] and then fails it.
  Method _tornWriteMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'tornWrite'
      ..returns = refer('void')
      ..docs.add(
        '/// Forwards the next [op] call to the delegate and then fails it: the '
        'durable write lands but its acknowledgement is torn.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
      )
      ..body = Code(
        '_faults.putIfAbsent(op, () => <_ArmedFault>[]).add(const _ArmedFault.torn());',
      ),
  );

  /// How many faults are queued for [op].
  Method _queuedFaultsMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = 'queuedFaults'
      ..returns = refer('int')
      ..docs.add('/// How many faults are currently queued for [op].')
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
      )
      ..body = Code('return _faults[op]?.length ?? 0;'),
  );

  /// Clears every queued fault and resets [calls] and [faultLog] to empty.
  Method _resetFaultsMethod() => Method(
    (m) => m
      ..name = 'resetFaults'
      ..returns = refer('void')
      ..docs.add(
        '/// Clears every queued fault and resets [calls] and [faultLog] to '
        'empty.',
      )
      ..body = Code(
        '_faults.clear();\n'
        '_calls.clear();\n'
        '_faultLog.clear();',
      ),
  );

  /// Dequeues the next fault armed for [op], or `null` when none is.
  ///
  /// A delay is awaited and a hang is parked on before the fault is dequeued;
  /// a failure or a torn write is returned so the decorated method can act on
  /// it.
  Method _takeMethod(_PortSpec spec) => Method(
    (m) => m
      ..name = '_take'
      ..returns = refer('Future<_ArmedFault?>')
      ..modifier = MethodModifier.async
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'op'
            ..type = refer(spec.opEnum),
        ),
      )
      ..body = Code(
        '_calls.add(op);\n'
        'final queue = _faults[op];\n'
        'if (queue == null || queue.isEmpty) return null;\n'
        'final fault = queue.removeAt(0);\n'
        'if (fault.delay != null) {\n'
        '  await Future<void>.delayed(fault.delay!);\n'
        '}\n'
        'if (fault.signal != null) {\n'
        '  await fault.signal!;\n'
        "  _faultLog.add('\${op.name}:hang');\n"
        '  return null;\n'
        '}\n'
        'if (fault.torn) {\n'
        "  _faultLog.add('\${op.name}:tornWrite');\n"
        '  return fault;\n'
        '}\n'
        'if (fault.failure != null) {\n'
        "  _faultLog.add('\${op.name}:fail');\n"
        '  return fault;\n'
        '}\n'
        "_faultLog.add('\${op.name}:delay');\n"
        'return null;',
      ),
  );

  /// One decorated port method: consume a fault, else forward to the delegate.
}
