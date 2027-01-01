part of 'testing_factory.dart';

extension _TestingFactoryWorld on TestingFactory {
  Parameter _namedDefaulted(String name, bool value) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..toThis = true
      ..defaultTo = literalBool(value).code,
  );

  /// A `final bool` field with a doc line.
  cb.Field _finalBoolField(String name, String doc) => cb.Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('bool')
      ..docs.add('/// $doc'),
  );

  /// The `certify` method over a [ZfaProofSuite].
  Method _certifyMethod() => Method(
    (m) => m
      ..name = 'certify'
      ..returns = refer('ZfaProofSuiteReport')
      ..docs.add(
        '/// Certifies [flows]: every seeded mutant in every flow must be '
        'killed.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'flows'
            ..type = refer('List<ZfaProofFlow>'),
        ),
      )
      ..body = Code('return ZfaProofSuite(flows: flows).certifyAll();'),
  );

  /// The `static const` four-world list.
  cb.Field _worldsField() => cb.Field(
    (f) => f
      ..name = 'worlds'
      ..static = true
      ..modifier = FieldModifier.constant
      ..type = refer('List<String>')
      ..docs.add(
        '/// The three storage worlds a self-host proof runs, in canonical '
        'order.',
      )
      ..assignment = literalList(<String>['InMemory', 'SQLite', 'FileWal'])
          .code,
  );

  /// The `run` method: one behavior program across every world binding.
  Method _runMethod() => Method(
    (m) => m
      ..name = 'run'
      ..returns = refer('Map<String, ZfaDiffOutcome>')
      ..docs.add(
        '/// Runs [bindings] once per world and returns each world\'s full '
        '[ZfaDiffOutcome] — passed flag and payload — so a world that throws '
        'is contained as its outcome, never flattened to its payload, and a '
        'broken world never crashes the gate.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'bindings'
            ..type = refer('Map<String, Object? Function()>'),
        ),
      )
      ..body = Block.of([
        declareFinal('outcomes')
            .assign(literalMap({}, refer('String'), refer('ZfaDiffOutcome')))
            .statement,
        ForInLoop(
          (f) => f
            ..variable = declareFinal('entry')
            ..object = refer('bindings').property('entries')
            ..body = Block.of([
              refer('outcomes')
                  .index(refer('entry').property('key'))
                  .assign(
                    refer('ZfaDiffOutcome')
                        .property('of')
                        .call([refer('entry').property('value')]),
                  )
                  .statement,
            ]),
        ),
        refer('outcomes').returned.statement,
      ]),
  );

  /// The `isParity` method: every world landed the same outcome.
  Method _isParityMethod() => Method(
    (m) => m
      ..name = 'isParity'
      ..returns = refer('bool')
      ..docs.add(
        '/// Whether every world landed the same outcome — the parity '
        'verdict. The key set must match [worlds] exactly, every outcome '
        'must have passed (a thrown world never reads as parity), and '
        'payloads are compared with deep equality so structurally-equal '
        'collections do not read as drift.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'outcomes'
            ..type = refer('Map<String, ZfaDiffOutcome>'),
        ),
      )
      ..body = Code(
        'if (outcomes.length != worlds.length) return false;\n'
        'for (final world in worlds) {\n'
        '  if (!outcomes.containsKey(world)) return false;\n'
        '}\n'
        'final first = outcomes.values.first;\n'
        'if (!first.passed) return false;\n'
        'return outcomes.values.every((outcome) =>\n'
        '      outcome.passed && _deepEquals(outcome.payload, first.payload));',
      ),
  );

  /// The `runDurable` method: a faulted and a clean world must converge.
  Method _runDurableMethod() => Method(
    (m) => m
      ..name = 'runDurable'
      ..returns = refer('Future<bool>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// Runs [program] once per world and reports whether every world '
        'ended with identical task-store contents (including checkpoints) '
        'and identical outbox state (including the cursor). The world keys '
        'must match between the task and outbox maps; a world with an '
        'outbox but no task binding — or the reverse — is not comparable '
        'and answers `false`.',
      )
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'tasks'
            ..named = true
            ..required = true
            ..type = refer('Map<String, ZfaTaskStorage>'),
        ),
        Parameter(
          (p) => p
            ..name = 'outboxes'
            ..named = true
            ..required = true
            ..type = refer('Map<String, ZfaOutboxStorage>'),
        ),
        Parameter(
          (p) => p
            ..name = 'program'
            ..named = true
            ..required = true
            ..type = refer(
              'Future<void> Function('
              'String world, ZfaTaskStorage tasks, ZfaOutboxStorage outbox)',
            ),
        ),
      ])
      ..body = Code(
        'if (tasks.length != outboxes.length) return false;\n'
        'for (final key in tasks.keys) {\n'
        '  if (!outboxes.containsKey(key)) return false;\n'
        '}\n'
        'if (tasks.isEmpty) return true;\n'
        'for (final entry in tasks.entries) {\n'
        '  final outbox = outboxes[entry.key];\n'
        '  if (outbox == null) return false;\n'
        '  await program(entry.key, entry.value, outbox);\n'
        '}\n'
        'final snapshots = <String, String>{};\n'
        'for (final entry in tasks.entries) {\n'
        '  final outbox = outboxes[entry.key]!;\n'
        '  snapshots[entry.key] = zfaCanonicalJson(<String, Object?>{\n'
        "    'tasks': await taskSnapshot(entry.value),\n"
        "    'outbox': await outboxSnapshot(outbox),\n"
        "    'cursor': await outbox.loadCursor(),\n"
        '  });\n'
        '}\n'
        'final first = snapshots.values.first;\n'
        'return snapshots.values.every((snapshot) => snapshot == first);',
      ),
  );

  /// The `taskSnapshot` method: canonical, sorted task and checkpoint wires.
  Method _taskSnapshotMethod() => Method(
    (m) => m
      ..name = 'taskSnapshot'
      ..returns = refer('Future<List<String>>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// The canonical wire of every incomplete task and its checkpoints, '
        'sorted, so two worlds compare by value instead of by iteration '
        'order.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'storage'
            ..type = refer('ZfaTaskStorage'),
        ),
      )
      ..body = Code(
        'final records = await storage.listIncompleteTasks();\n'
        'final wires = <String>[];\n'
        'for (final record in records) {\n'
        '  wires.add(zfaCanonicalJson(record.toWire()));\n'
        '  for (final checkpoint in await storage.loadCheckpoints(record.taskId)) {\n'
        '    wires.add(zfaCanonicalJson(checkpoint.toWire()));\n'
        '  }\n'
        '}\n'
        'wires.sort();\n'
        'return wires;',
      ),
  );

  /// The `outboxSnapshot` method: canonical, sorted outbox wires.
  Method _outboxSnapshotMethod() => Method(
    (m) => m
      ..name = 'outboxSnapshot'
      ..returns = refer('Future<List<String>>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// The canonical wire of every pending outbox entry, sorted, so two '
        'worlds compare by value instead of by iteration order.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'storage'
            ..type = refer('ZfaOutboxStorage'),
        ),
      )
      ..body = Code(
        'final entries = await storage.readPending();\n'
        'final wires = <String>[\n'
        '  for (final entry in entries) zfaCanonicalJson(entry.toWire()),\n'
        ']..sort();\n'
        'return wires;',
      ),
  );

  /// The private `_deepEquals` helper, mirroring core's `zfaDeepEquals`.
  ///
  /// Core's `ZfaWorldDifferentialGate` compares payloads with
  /// `zfaDeepEquals`, but that helper is not part of the published
  /// `package:zuraffa_core` barrel, so the emitted gate carries its own
  /// structural comparison to match core semantics without an unavailable
  /// import.
  Method _deepEqualsMethod() => Method(
    (m) => m
      ..name = '_deepEquals'
      ..returns = refer('bool')
      ..static = true
      ..docs.add(
        '/// Structural deep equality over the wire value model, matching '
        'core\'s `zfaDeepEquals` — `==` on a [List] or [Map] is identity, '
        'so nested collections need a recursive comparison.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'a'
            ..type = refer('Object?'),
        ),
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'b'
            ..type = refer('Object?'),
        ),
      )
      ..body = Code(
        'if (identical(a, b)) return true;\n'
        'if (a is Map && b is Map) {\n'
        '  if (a.length != b.length) return false;\n'
        '  for (final key in a.keys) {\n'
        '    if (!b.containsKey(key)) return false;\n'
        '    if (!_deepEquals(a[key], b[key])) return false;\n'
        '  }\n'
        '  return true;\n'
        '}\n'
        'if (a is List && b is List) {\n'
        '  if (a.length != b.length) return false;\n'
        '  for (var i = 0; i < a.length; i++) {\n'
        '    if (!_deepEquals(a[i], b[i])) return false;\n'
        '  }\n'
        '  return true;\n'
        '}\n'
        'return a == b;',
      ),
  );

  /// The `faultableOps` getter shared by the two fault-injecting artifacts.
}
