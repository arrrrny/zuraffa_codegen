part of 'xray_seam_factory.dart';

extension XrayStateEmitter on XraySeamFactory {
  Class _uiHookClass() => Class((c) {
    c
      ..name = 'ZfaXrayUiHook'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.add(
        '/// The narrow tree/diff seam `zuraffa_ui` attaches to when it mounts\n'
        '/// (arrrrny/zuraffa_ui#181).\n'
        '///\n'
        '/// The seam stays UI-kit agnostic: a pure-Dart app registers nothing\n'
        '/// and the `tree`/`diff` probes answer a structured `AppFailure`\n'
        '/// instead of pretending the app renders no nodes.',
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'treeJson'
            ..returns = refer('Map<String, Object?>')
            ..docs.add(
              '/// The rendered `UiNode` tree, keyed by `contractId`.',
            ),
        ),
        Method(
          (m) => m
            ..name = 'diffJson'
            ..returns = refer('Map<String, Object?>')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'before'
                  ..type = refer('Map<String, Object?>'),
              ),
              Parameter(
                (p) => p
                  ..name = 'after'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..docs.add(
              '/// The structural diff between two captured trees, keyed by\n'
              '/// `contractId`.',
            ),
        ),
        Method(
          (m) => m
            ..name = 'query'
            ..returns = refer('Map<String, Object?>')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'request'
                  ..type = refer('Map<String, Object?>'),
              ),
            )
            ..docs.add(
              '/// The live resolved state (text, value, bounds,\n'
              '/// hit-testability) of a `contractId` or predicate.',
            ),
        ),
        Method(
          (m) => m
            ..name = 'act'
            ..returns = refer('Future<Map<String, Object?>>')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'request'
                  ..type = refer('Map<String, Object?>'),
              ),
            )
            ..docs.add(
              '/// Performs one UI action on a target and answers its outcome.',
            ),
        ),
      ]);
  });

  Class _intentBindingClass() => Class((c) {
    c
      ..name = 'ZfaXrayIntentBinding'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One `@ZorphyIntent` the seam can decode and dispatch.\n'
        '///\n'
        '/// `decode` is the intent\'s generated `fromWire` with\n'
        '/// `ZorphyWireMode.strict`; the seam never hand-writes a JSON\n'
        '/// decoder. `dispatch` runs the intent through the app\'s own\n'
        '/// generated use case, so the answer is the app\'s verdict.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'decode'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'ZorphyIntentBase Function(Map<String, Object?> wire)',
            ),
        ),
        Field(
          (f) => f
            ..name = 'dispatch'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(ZorphyIntentBase intent)'),
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'decode'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'dispatch'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]);
        }),
      );
  });

  Class _streamBindingClass() => Class((c) {
    c
      ..name = 'ZfaXrayStreamBinding'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One named event stream the `ext.zuraffa.stream.*` extensions can\n'
        '/// open, poll and cancel.',
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = 'open'
            ..modifier = FieldModifier.final$
            ..type = refer(
              'Stream<Map<String, Object?>> Function(Map<String, Object?> payload)',
            ),
        ),
      )
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'open'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            );
        }),
      );
  });

  Field _prefixConstant() => Field((f) {
    f
      ..modifier = FieldModifier.constant
      ..name = 'kZfaXrayExtensionPrefix'
      ..type = refer('String')
      ..assignment = literalString('ext.zuraffa.').code
      ..docs.add(
        '/// The method-name prefix every registered extension carries.',
      );
  });

  Class _streamStateClass() => Class((c) {
    c
      ..name = '_ZfaXrayStream'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// One open stream: its subscription and the events buffered since\n'
        '/// the last poll.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'subscription'
            ..late = true
            ..modifier = FieldModifier.final$
            ..type = refer('StreamSubscription<Map<String, Object?>>'),
        ),
        Field(
          (f) => f
            ..name = 'events'
            ..modifier = FieldModifier.final$
            ..type = refer('List<Map<String, Object?>>')
            ..assignment = Code('<Map<String, Object?>>[]'),
        ),
        Field(
          (f) => f
            ..name = 'failure'
            ..type = refer('AppFailure?'),
        ),
        Field(
          (f) => f
            ..name = 'done'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
        Field(
          (f) => f
            ..name = 'droppedEvents'
            ..type = refer('int')
            ..assignment = literalNum(0).code
            ..docs.add(
              '/// Events dropped from the front of [events] once the buffer\n'
              '/// reached its cap, so a runaway stream stays bounded.',
            ),
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'source'
                  ..type = refer('Stream<Map<String, Object?>>'),
              ),
            )
            ..body = Code(
              'subscription = source.listen(\n'
              '  _bufferEvent,\n'
              '  onError: (Object error) {\n'
              '    failure = error is AppFailure\n'
              '        ? error\n'
              '        : AppFailure.unexpected(\n'
              "            message: '\$error',\n"
              "            code: 'xray.stream.error',\n"
              '          );\n'
              '  },\n'
              '  onDone: () => done = true,\n'
              ');',
            );
        }),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = '_bufferEvent'
            ..returns = refer('void')
            ..docs.add(
              '/// Buffers one event, dropping the oldest once the buffer holds\n'
              '/// [maxBufferedEvents] entries so a runaway stream cannot grow\n'
              '/// unbounded.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'event'
                  ..type = refer('Map<String, Object?>'),
              ),
            )
            ..body = Code(
              'const int maxBufferedEvents = 1000;\n'
              '  if (events.length >= maxBufferedEvents) {\n'
              '    events.removeAt(0);\n'
              '    droppedEvents += 1;\n'
              '  }\n'
              '  events.add(event);',
            ),
        ),
      );
  });

  Class _stateClass() => Class((c) {
    c
      ..name = '_ZfaXrayState'
      ..modifier = ClassModifier.final$
      ..docs.add(
        '/// Everything one installed seam holds, all of it debug-only.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'store'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaStore'),
        ),
        Field(
          (f) => f
            ..name = 'navigation'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaNavigationPort'),
        ),
        Field(
          (f) => f
            ..name = 'intents'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, ZfaXrayIntentBinding>'),
        ),
        Field(
          (f) => f
            ..name = 'streams'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, ZfaXrayStreamBinding>'),
        ),
        Field(
          (f) => f
            ..name = 'openStreams'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, _ZfaXrayStream>')
            ..assignment = Code('<String, _ZfaXrayStream>{}'),
        ),
        Field(
          (f) => f
            ..name = 'evictedDoneStreams'
            ..modifier = FieldModifier.final$
            ..type = refer('List<String>')
            ..assignment = Code('<String>[]')
            ..docs.add(
              '/// Ids evicted from [openStreams] after a stream finished and\n'
              '/// drained, so cancelling one is a clean no-op instead of\n'
              '/// notFound. Bounded like every other seam structure: the\n'
              '/// oldest id drops out once the tombstone holds its cap.',
            ),
        ),
        Field(
          (f) => f
            ..name = 'ui'
            ..type = refer('ZfaXrayUiHook?'),
        ),
        Field(
          (f) => f
            ..name = 'taskRunner'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaTaskRunner?'),
        ),
        Field(
          (f) => f
            ..name = 'lastTree'
            ..type = refer('Map<String, Object?>?'),
        ),
        Field(
          (f) => f
            ..name = 'lastDispatchFailure'
            ..type = refer('String?')
            ..docs.add(
              '/// The last asynchronous intent failure a fire-and-forget\n'
              '/// dispatch reported, surfaced by the describe probe.',
            ),
        ),
        Field(
          (f) => f
            ..name = 'nextStreamId'
            ..type = refer('int')
            ..assignment = literalNum(1).code,
        ),
      ])
      ..constructors.add(
        Constructor((ctor) {
          ctor
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'store'
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'navigation'
                  ..toThis = true,
              ),
            ])
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'intents'
                  ..named = true
                  ..defaultTo = Code('const <String, ZfaXrayIntentBinding>{}')
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'streams'
                  ..named = true
                  ..defaultTo = Code('const <String, ZfaXrayStreamBinding>{}')
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'taskRunner'
                  ..named = true
                  ..toThis = true,
              ),
            ]);
        }),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = '_markEvictedDone'
            ..returns = refer('void')
            ..docs.add(
              '/// Records [id] as evicted-done so a later cancel is a clean\n'
              '/// no-op. Bounded: the oldest id drops out at\n'
              '/// [maxEvictedDoneStreams] entries.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'id'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'const int maxEvictedDoneStreams = 64;\n'
              '  evictedDoneStreams.remove(id);\n'
              '  if (evictedDoneStreams.length >= maxEvictedDoneStreams) {\n'
              '    evictedDoneStreams.removeAt(0);\n'
              '  }\n'
              '  evictedDoneStreams.add(id);',
            ),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = '_isEvictedDone'
            ..returns = refer('bool')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'id'
                  ..type = refer('String'),
              ),
            )
            ..body = Code('return evictedDoneStreams.contains(id);'),
        ),
      );
  });

  Field _stateField() => Field((f) {
    f
      ..name = '_state'
      ..type = refer('_ZfaXrayState?')
      ..docs.add(
        '/// The debug-only seam state.\n'
        '///\n'
        '/// It is assigned exclusively from `zfaXrayInstall`\'s `assert`\n'
        '/// closure, so a release build carries neither the state nor the\n'
        '/// extensions that read it (`ZFA020` enforces the shape).',
      );
  });

  Field _pendingUiHookField() => Field((f) {
    f
      ..name = '_pendingUiHook'
      ..type = refer('ZfaXrayUiHook?')
      ..docs.add(
        '/// The UI hook registered before `zfaXrayInstall` ran.\n'
        '///\n'
        '/// `zfaXrayRegisterUiHook` stores it here while the seam is not\n'
        '/// installed and `zfaXrayInstall` adopts it (or `zfaXrayClearUiHook`\n'
        '/// drops it), so a pre-install registration is not silently lost.',
      );
  });
}
