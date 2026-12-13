/// The Layer 3 testing-axis factory (ZCG-011 / issue #107).
///
/// [TestingFactory] consumes [ZfaLayerSpec.testingContract] and emits the
/// `zuraffa_testing.dart` barrel plus the ten testing support files for
/// Layer 3 (`package:zuraffa`):
/// - `lib/zuraffa_testing.dart`
/// - `lib/src/testing/zfa_proof_harness.dart`
/// - `lib/src/testing/world_differential_gate.dart`
/// - `lib/src/testing/fault_injecting_datasource.dart`
/// - `lib/src/testing/fault_injecting_provider.dart`
/// - `lib/src/testing/fault_injecting_task_storage.dart`
/// - `lib/src/testing/fault_injecting_journal_storage.dart`
/// - `lib/src/testing/fault_injecting_outbox_storage.dart`
/// - `lib/src/testing/fault_injecting_idempotency_storage.dart`
/// - `lib/src/testing/lease_stealer.dart`
/// - `lib/src/testing/refresh_cycle_proof.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and every emitted file imports only the published
/// `package:zuraffa_core` surface it consumes — no cross-factory imports (leaf
/// axis), so the output resolves compiles-clean against pub.dev.
library;

import 'package:code_builder/code_builder.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The testing artifacts Layer 3 emits (plus the barrel).
enum TestingArtifact {
  /// The `zuraffa_testing.dart` public barrel.
  barrel,

  /// Seeded proof harness builder.
  zfaProofHarness,

  /// Cross-world differential gate.
  worldDifferentialGate,

  /// Fault-injecting data source decorator.
  faultInjectingDatasource,

  /// Fault-injecting provider decorator.
  faultInjectingProvider,

  /// Fault-injecting durable task storage decorator.
  faultInjectingTaskStorage,

  /// Fault-injecting write-ahead journal storage decorator.
  faultInjectingJournalStorage,

  /// Fault-injecting sync outbox storage decorator.
  faultInjectingOutboxStorage,

  /// Fault-injecting idempotency storage decorator.
  faultInjectingIdempotencyStorage,

  /// Lease stealer that re-owns or expires a durable task's lease.
  leaseStealer,

  /// Refresh-cycle proof harness driven by a virtual clock.
  refreshCycleProof,
}

/// The deterministic Layer 3 testing factory (ZCG-011 / issue #107).
final class TestingFactory {
  /// Creates a testing factory.
  const TestingFactory();

  /// Plans the testing files in sorted path order.
  List<FileOperation> emit({
    required ZfaLayerSpec spec,
    required String coreVersion,
    List<TestingArtifact> artifacts = TestingArtifact.values,
  }) {
    final files = <String, String>{
      for (final artifact in artifacts)
        _pathFor(artifact): _emitArtifact(
          spec.testingContract,
          coreVersion,
          artifact,
        ),
    };
    final paths = files.keys.toList()..sort();
    return [
      for (final path in paths)
        FileOperation.create(path: path, content: files[path]!),
    ];
  }

  /// The emitted path for [artifact].
  String _pathFor(TestingArtifact artifact) => switch (artifact) {
    TestingArtifact.barrel => 'lib/zuraffa_testing.dart',
    TestingArtifact.zfaProofHarness => 'lib/src/testing/zfa_proof_harness.dart',
    TestingArtifact.worldDifferentialGate =>
      'lib/src/testing/world_differential_gate.dart',
    TestingArtifact.faultInjectingDatasource =>
      'lib/src/testing/fault_injecting_datasource.dart',
    TestingArtifact.faultInjectingProvider =>
      'lib/src/testing/fault_injecting_provider.dart',
    TestingArtifact.faultInjectingTaskStorage =>
      'lib/src/testing/fault_injecting_task_storage.dart',
    TestingArtifact.faultInjectingJournalStorage =>
      'lib/src/testing/fault_injecting_journal_storage.dart',
    TestingArtifact.faultInjectingOutboxStorage =>
      'lib/src/testing/fault_injecting_outbox_storage.dart',
    TestingArtifact.faultInjectingIdempotencyStorage =>
      'lib/src/testing/fault_injecting_idempotency_storage.dart',
    TestingArtifact.leaseStealer => 'lib/src/testing/lease_stealer.dart',
    TestingArtifact.refreshCycleProof =>
      'lib/src/testing/refresh_cycle_proof.dart',
  };

  /// The class name for [artifact] (`null` for the barrel).
  String? _className(TestingArtifact artifact) => switch (artifact) {
    TestingArtifact.barrel => null,
    TestingArtifact.zfaProofHarness => 'ZfaProofHarnessBuilder',
    TestingArtifact.worldDifferentialGate => 'WorldDifferentialGate',
    TestingArtifact.faultInjectingDatasource => 'FaultInjectingDataSource',
    TestingArtifact.faultInjectingProvider => 'FaultInjectingProvider',
    TestingArtifact.faultInjectingTaskStorage => 'FaultInjectingTaskStorage',
    TestingArtifact.faultInjectingJournalStorage =>
      'FaultInjectingJournalStorage',
    TestingArtifact.faultInjectingOutboxStorage =>
      'FaultInjectingOutboxStorage',
    TestingArtifact.faultInjectingIdempotencyStorage =>
      'FaultInjectingIdempotencyStorage',
    TestingArtifact.leaseStealer => 'LeaseStealer',
    TestingArtifact.refreshCycleProof => 'RefreshCycleProof',
  };

  /// Emits one testing file for [artifact].
  String _emitArtifact(
    ZfaTestingContract contract,
    String coreVersion,
    TestingArtifact artifact,
  ) {
    final spec = Library((lib) {
      if (artifact == TestingArtifact.barrel) {
        for (final target in _barrelTargets) {
          lib.directives.add(Directive.export(target));
        }
        return;
      }
      for (final url in _kernelImports(artifact, coreVersion)) {
        lib.directives.add(Directive.import(url));
      }
      final portSpec = _portSpec(artifact);
      if (portSpec != null) {
        lib.body.addAll([
          _storageOpEnum(portSpec),
          _armedFaultClass(),
          _faultInjectingStorageClass(portSpec),
        ]);
        return;
      }
      if (artifact == TestingArtifact.leaseStealer) {
        lib.body.add(_leaseStealerClass());
        return;
      }
      if (artifact == TestingArtifact.refreshCycleProof) {
        lib.body.addAll([
          _refreshCycleProofClass(),
          _refreshCycleScenarioClass(),
          _refreshCycleScenarioProofClass(),
        ]);
        return;
      }
      final className = _className(artifact)!;
      lib.body.add(
        Class((b) {
          b
            ..name = className
            ..modifier = ClassModifier.final$
            ..docs.add('/// Layer 3 `$className` testing artifact (ZCG-011).');
          _configureMembers(b, contract, artifact);
        }),
      );
    });
    return '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(spec)}';
  }

  /// Adds the members each non-barrel artifact carries.
  void _configureMembers(
    ClassBuilder b,
    ZfaTestingContract contract,
    TestingArtifact artifact,
  ) {
    switch (artifact) {
      case TestingArtifact.barrel:
        break;
      case TestingArtifact.zfaProofHarness:
        b
          ..constructors.add(
            Constructor(
              (c) => c
                ..constant = true
                ..optionalParameters.addAll([
                  _namedDefaulted('injectFakes', contract.injectFakes),
                  _namedDefaulted(
                    'deterministicClock',
                    contract.deterministicClock,
                  ),
                ]),
            ),
          )
          ..fields.addAll([
            _finalBoolField(
              'injectFakes',
              'Whether providers are replaced with fakes under test.',
            ),
            _finalBoolField(
              'deterministicClock',
              'Whether the clock is pinned to a deterministic source.',
            ),
          ])
          ..methods.add(_certifyMethod());
      case TestingArtifact.worldDifferentialGate:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..fields.add(_worldsField())
          ..methods.addAll([
            _runMethod(),
            _isParityMethod(),
            _runDurableMethod(),
            _taskSnapshotMethod(),
            _outboxSnapshotMethod(),
            _deepEqualsMethod(),
          ]);
      case TestingArtifact.faultInjectingDatasource:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _faultableOpsGetter(
              'The store operations a fault can be armed for, in '
              'declaration order.',
            ),
          );
      case TestingArtifact.faultInjectingProvider:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _faultableOpsGetter(
              'The store operations a provider fault can target, in '
              'declaration order.',
            ),
          );
      case TestingArtifact.faultInjectingTaskStorage ||
          TestingArtifact.faultInjectingJournalStorage ||
          TestingArtifact.faultInjectingOutboxStorage ||
          TestingArtifact.faultInjectingIdempotencyStorage ||
          TestingArtifact.leaseStealer ||
          TestingArtifact.refreshCycleProof:
        // Emitted as dedicated declarations before this switch is reached.
        break;
    }
  }

  /// A named, defaulted `bool` constructor parameter sourced from the contract.
  Parameter _namedDefaulted(String name, bool value) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..toThis = true
      ..defaultTo = literalBool(value).code,
  );

  /// A `final bool` field with a doc line.
  Field _finalBoolField(String name, String doc) => Field(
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
  Field _worldsField() => Field(
    (f) => f
      ..name = 'worlds'
      ..static = true
      ..modifier = FieldModifier.constant
      ..type = refer('List<String>')
      ..docs.add(
        '/// The four storage worlds a self-host proof runs, in canonical '
        'order.',
      )
      ..assignment = literalList(<String>[
        'InMemory',
        'Hive',
        'SQLite',
        'FileWal',
      ]).code,
  );

  /// The `run` method: one behavior program across every world binding.
  Method _runMethod() => Method(
    (m) => m
      ..name = 'run'
      ..returns = refer('Map<String, Object?>')
      ..docs.add(
        '/// Runs [bindings] once per world and returns each world\'s outcome. '
        'A world that throws is contained as its error payload via '
        '[ZfaDiffOutcome], so a broken world never crashes the gate.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'bindings'
            ..type = refer('Map<String, Object? Function()>'),
        ),
      )
      ..body = Code(
        'final outcomes = <String, Object?>{};\n'
        'for (final entry in bindings.entries) {\n'
        '  outcomes[entry.key] = ZfaDiffOutcome.of(entry.value).payload;\n'
        '}\n'
        'return outcomes;',
      ),
  );

  /// The `isParity` method: every world landed the same payload.
  Method _isParityMethod() => Method(
    (m) => m
      ..name = 'isParity'
      ..returns = refer('bool')
      ..docs.add(
        '/// Whether every world landed the same payload — the parity '
        'verdict. The key set must match [worlds] exactly, and payloads '
        'are compared with deep equality so structurally-equal '
        'collections do not read as drift.',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'outcomes'
            ..type = refer('Map<String, Object?>'),
        ),
      )
      ..body = Code(
        'if (outcomes.length != worlds.length) return false;\n'
        'for (final world in worlds) {\n'
        '  if (!outcomes.containsKey(world)) return false;\n'
        '}\n'
        'final first = outcomes.values.first;\n'
        'return outcomes.values.every((payload) => _deepEquals(payload, first));',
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
        'ended with identical task-store contents and identical outbox '
        'state. A world missing its outbox binding is not comparable and '
        'answers `false`.',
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
        '  });\n'
        '}\n'
        'final first = snapshots.values.first;\n'
        'return snapshots.values.every((snapshot) => snapshot == first);',
      ),
  );

  /// The `taskSnapshot` method: canonical, sorted task wires.
  Method _taskSnapshotMethod() => Method(
    (m) => m
      ..name = 'taskSnapshot'
      ..returns = refer('Future<List<String>>')
      ..modifier = MethodModifier.async
      ..docs.add(
        '/// The canonical wire of every incomplete task, sorted, so two '
        'worlds compare by value instead of by iteration order.',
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
        'final wires = <String>[\n'
        '  for (final record in records) zfaCanonicalJson(record.toWire()),\n'
        ']..sort();\n'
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
        Field(
          (f) => f
            ..name = 'failure'
            ..modifier = FieldModifier.final$
            ..type = refer('AppFailure?'),
        ),
        Field(
          (f) => f
            ..name = 'delay'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration?'),
        ),
        Field(
          (f) => f
            ..name = 'signal'
            ..modifier = FieldModifier.final$
            ..type = refer('Future<void>?'),
        ),
        Field(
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
        Field(
          (f) => f
            ..name = 'delegate'
            ..modifier = FieldModifier.final$
            ..type = refer(spec.portType),
        ),
        Field(
          (f) => f
            ..name = '_faults'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<${spec.opEnum}, List<_ArmedFault>>')
            ..assignment = Code('<${spec.opEnum}, List<_ArmedFault>>{}'),
        ),
        Field(
          (f) => f
            ..name = '_calls'
            ..modifier = FieldModifier.final$
            ..type = refer('List<${spec.opEnum}>')
            ..assignment = Code('<${spec.opEnum}>[]'),
        ),
        Field(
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
      ..body = Code(
        '_faults'
        '.putIfAbsent(op, () => <_ArmedFault>[])'
        '.add(_ArmedFault.failure(failure));',
      ),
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
      ..body = Code(
        'if (times < 1) {\n'
        "  throw ArgumentError.value(times, 'times', 'must be positive');\n"
        '}\n'
        'final queue = _faults.putIfAbsent(op, () => <_ArmedFault>[]);\n'
        'for (var i = 0; i < times; i++) {\n'
        '  queue.add(_ArmedFault.failure(failure));\n'
        '}',
      ),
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
      ..body = Code(
        '_faults'
        '.putIfAbsent(op, () => <_ArmedFault>[])'
        '.add(_ArmedFault.delay(by));',
      ),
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
      ..body = Code(
        '_faults'
        '.putIfAbsent(op, () => <_ArmedFault>[])'
        '.add(_ArmedFault.hang(signal));',
      ),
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
        Field(
          (f) => f
            ..name = 'storage'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaTaskStorage'),
        ),
        Field(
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
  Class _refreshCycleProofClass() => Class(
    (b) => b
      ..name = 'RefreshCycleProof'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Drives refresh cycles under a [ZfaVirtualClock] and records what',
        '/// fired.',
        '///',
        '/// No wall-clock wait is ever performed: [runCycle] advances simulated',
        '/// time by [interval], runs the cycle, and records the virtual instant',
        '/// it fired at.',
      ])
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'clock'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaVirtualClock'),
        ),
        Field(
          (f) => f
            ..name = 'interval'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration'),
        ),
        Field(
          (f) => f
            ..name = '_firedAtMillis'
            ..modifier = FieldModifier.final$
            ..type = refer('List<int>')
            ..assignment = Code('<int>[]'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'interval'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'firedAtMillis'
            ..type = MethodType.getter
            ..returns = refer('List<int>')
            ..docs.add('/// The virtual instants a refresh fired at, in order.')
            ..body = Code('return List<int>.unmodifiable(_firedAtMillis);'),
        ),
        Method(
          (m) => m
            ..name = 'runCycle'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Advances one [interval], runs [onRefresh], and records the '
              'instant it fired at.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'onRefresh'
                  ..type = refer('Future<void> Function(ZfaClock clock)'),
              ),
            )
            ..body = Code(
              'clock.advance(interval);\n'
              'await onRefresh(clock);\n'
              '_firedAtMillis.add(clock.nowMillis);',
            ),
        ),
        Method(
          (m) => m
            ..name = 'run'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Runs [cycles] refresh cycles under the virtual clock.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'cycles'
                  ..type = refer('int'),
              ),
              Parameter(
                (p) => p
                  ..name = 'onRefresh'
                  ..type = refer('Future<void> Function(ZfaClock clock)'),
              ),
            ])
            ..body = Code(
              'for (var i = 0; i < cycles; i++) {\n'
              '  await runCycle(onRefresh);\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = 'expectFired'
            ..returns = refer('void')
            ..docs.add('/// Asserts exactly [count] refreshes fired.')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'count'
                  ..type = refer('int'),
              ),
            )
            ..body = Code(
              'if (_firedAtMillis.length != count) {\n'
              '  throw ZfaMisuseError(\n'
              "    'expected \$count refresh cycles, fired "
              "\${_firedAtMillis.length}',\n"
              "    fixHint: 'run the cycles before asserting the fired count',\n"
              '  );\n'
              '}',
            ),
        ),
      ]),
  );

  /// The restartable refresh cycle: kill a phase, restart, and prove fetch
  /// memoization plus publish idempotency.
  Class _refreshCycleScenarioClass() => Class(
    (b) => b
      ..name = 'RefreshCycleScenario'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// A restartable refresh cycle: each seller fetches its targets',
        '/// (memoized, so a committed fetch never repeats) and publishes each',
        '/// listing exactly once (idempotent, so a restart never republishes).',
        '///',
        '/// [killBefore] simulates the process dying mid-phase and [restart]',
        '/// re-runs the cycle over the same memo and idempotency sets, which is',
        '/// the refresh-cycle proof: a fetch phase that committed is not',
        '/// re-fetched, and a publish is not redone.',
      ])
      ..fields.addAll([
        _finalField('loadListings', 'Future<List<Object?>> Function()', [
          '/// Reads the listings the cycle refreshes.',
        ]),
        _finalField('publish', 'Future<void> Function(Object? listing)', [
          '/// Publishes one listing.',
        ]),
        _finalField('listingKey', 'String Function(Object? listing)', [
          '/// The stable key of a listing, used for the publish identity.',
        ]),
        _finalIntField('sellers', 'How many sellers run each cycle.'),
        _finalIntField(
          'targetsPerSeller',
          'How many listings each seller refreshes.',
        ),
        _mutableField('_fetched', 'Set<String>', '<String>{}'),
        _mutableField('_published', 'Set<String>', '<String>{}'),
        _mutableField('_fetchCounts', 'Map<int, int>', '<int, int>{}'),
        _mutableField('_publishCounts', 'Map<String, int>', '<String, int>{}'),
        _mutableField(
          '_killBefore',
          'Map<int, Set<String>>',
          '<int, Set<String>>{}',
        ),
        Field(
          (f) => f
            ..name = '_restart'
            ..type = refer('bool')
            ..assignment = literalFalse.code,
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'loadListings'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'publish'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'listingKey'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'sellers'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalNum(1).code,
              ),
              Parameter(
                (p) => p
                  ..name = 'targetsPerSeller'
                  ..named = true
                  ..toThis = true
                  ..defaultTo = literalNum(1).code,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'killBefore'
            ..returns = refer('RefreshCycleScenario')
            ..docs.add(
              '/// Kills [seller]\'s [phase] on the first pass (`fetch` or '
              '`publish`), simulating the process dying mid-phase.',
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'phase'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..named = true
                  ..required = true
                  ..type = refer('int'),
              ),
            ])
            ..body = Code(
              '_killBefore.putIfAbsent(seller, () => <String>{}).add(phase);\n'
              'return this;',
            ),
        ),
        Method(
          (m) => m
            ..name = 'restart'
            ..returns = refer('RefreshCycleScenario')
            ..docs.add(
              '/// Re-runs the cycle after the kill over the same memo and '
              'idempotency sets. One restart per run is supported.',
            )
            ..body = Code('_restart = true;\nreturn this;'),
        ),
        Method(
          (m) => m
            ..name = 'run'
            ..returns = refer('Future<RefreshCycleScenarioProof>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Runs the scenario under [clock] and returns its proof.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..type = refer('ZfaVirtualClock'),
              ),
            )
            ..body = Code(
              'final listings = await loadListings();\n'
              'for (var pass = 0; pass < 2; pass++) {\n'
              '  var killed = false;\n'
              '  outer:\n'
              '  for (var seller = 0; seller < sellers; seller++) {\n'
              '    final targets = listings\n'
              '        .skip(seller * targetsPerSeller)\n'
              '        .take(targetsPerSeller)\n'
              '        .toList(growable: false);\n'
              '    for (final listing in targets) {\n'
              '      final fetchKey = listingKey(listing);\n'
              '      if (!_fetched.contains(fetchKey)) {\n'
              "        if (_consumeKill(seller, 'fetch')) {\n"
              '          killed = true;\n'
              '          break outer;\n'
              '        }\n'
              '        _fetched.add(fetchKey);\n'
              '        _fetchCounts[seller] = (_fetchCounts[seller] ?? 0) + 1;\n'
              '        clock.advance(const Duration(milliseconds: 1));\n'
              '      }\n'
              '      final publishKey = listingKey(listing);\n'
              '      if (!_published.contains(publishKey)) {\n'
              "        if (_consumeKill(seller, 'publish')) {\n"
              '          killed = true;\n'
              '          break outer;\n'
              '        }\n'
              '        await publish(listing);\n'
              '        _published.add(publishKey);\n'
              '        _publishCounts[publishKey] =\n'
              '            (_publishCounts[publishKey] ?? 0) + 1;\n'
              '        clock.advance(const Duration(milliseconds: 1));\n'
              '      }\n'
              '    }\n'
              '  }\n'
              '  if (!killed || !_restart) break;\n'
              '  _restart = false;\n'
              '}\n'
              '_restart = false;\n'
              'return RefreshCycleScenarioProof(\n'
              '  fetchCounts: Map<int, int>.unmodifiable(_fetchCounts),\n'
              '  publishCounts: Map<String, int>.unmodifiable(_publishCounts),\n'
              '  listings: List<Object?>.unmodifiable(listings),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = '_consumeKill'
            ..returns = refer('bool')
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..type = refer('int'),
              ),
              Parameter(
                (p) => p
                  ..name = 'phase'
                  ..type = refer('String'),
              ),
            ])
            ..body = Code(
              'final phases = _killBefore[seller];\n'
              'if (phases == null) return false;\n'
              'return phases.remove(phase);',
            ),
        ),
      ]),
  );

  /// What a [RefreshCycleScenario] observed.
  Class _refreshCycleScenarioProofClass() => Class(
    (b) => b
      ..name = 'RefreshCycleScenarioProof'
      ..modifier = ClassModifier.final$
      ..docs.add('/// What a [RefreshCycleScenario] observed.')
      ..fields.addAll([
        _finalField('fetchCounts', 'Map<int, int>', [
          '/// Fetches performed, by seller.',
        ]),
        _finalField('publishCounts', 'Map<String, int>', [
          '/// Publishes performed, by listing key.',
        ]),
        _finalField('listings', 'List<Object?>', [
          '/// The listings the scenario last read from its store.',
        ]),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'fetchCounts'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'publishCounts'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'listings'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'fetchCount'
            ..returns = refer('int')
            ..docs.add('/// How many fetches [seller] performed.')
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'seller'
                  ..named = true
                  ..required = true
                  ..type = refer('int'),
              ),
            )
            ..body = Code('return fetchCounts[seller] ?? 0;'),
        ),
        Method(
          (m) => m
            ..name = 'publishCount'
            ..returns = refer('int')
            ..docs.add('/// How many times [listing] was published.')
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'listing'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
            )
            ..body = Code('return publishCounts[listing] ?? 0;'),
        ),
      ]),
  );

  /// A non-final field with an initializer.
  Field _mutableField(String name, String type, String initializer) => Field(
    (f) => f
      ..name = name
      ..type = refer(type)
      ..assignment = Code(initializer),
  );

  /// A `final` field with a doc comment.
  Field _finalField(String name, String type, List<String> docs) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer(type)
      ..docs.addAll(docs),
  );

  /// A `final int` field with a doc comment.
  Field _finalIntField(String name, String doc) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('int')
      ..docs.add('/// $doc'),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

/// The barrel's re-export targets, in sorted order.
const List<String> _barrelTargets = <String>[
  'src/testing/fault_injecting_datasource.dart',
  'src/testing/fault_injecting_idempotency_storage.dart',
  'src/testing/fault_injecting_journal_storage.dart',
  'src/testing/fault_injecting_outbox_storage.dart',
  'src/testing/fault_injecting_provider.dart',
  'src/testing/fault_injecting_task_storage.dart',
  'src/testing/lease_stealer.dart',
  'src/testing/refresh_cycle_proof.dart',
  'src/testing/world_differential_gate.dart',
  'src/testing/zfa_proof_harness.dart',
];

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';

/// The testing barrel of the kernel.
///
/// `zuraffa_core` 8.0.0-dev.34 moved the proof machinery out of the production
/// surface (kernel #294/#302): `ZfaVirtualClock`, the seeded-mutant
/// `ZfaProofHarness`/`ZfaProofSuite`, `ZfaBoundaryFuzzRunner`,
/// `ZfaWireBoundaryProof` and `ZfaWorldDifferentialGate` are exported from
/// `package:zuraffa_core/testing.dart` and no longer from the runtime barrels,
/// because they are test-only and must not sit in a runtime import graph. A
/// proof artifact emitted for a `dev.34` target that keeps importing
/// `zuraffa_core.dart` fails `dart analyze --fatal-infos` with
/// `undefined_class`.
const String _zuraffaTestingUrl = 'package:zuraffa_core/testing.dart';

/// The first kernel release that keeps the proof machinery in `testing.dart`
/// rather than the runtime barrels (kernel #294/#302).
///
/// Emission is keyed on the version the caller is emitting *against*, because
/// the same emitted file cannot satisfy both surfaces: under `dev.33` a
/// `testing.dart` import contributes nothing and `unused_import` is fatal
/// here, while under `dev.34` the proof names are simply absent from the
/// runtime barrel. Targeting the caller's declared kernel is therefore the
/// only correct answer, and it is why this factory takes `coreVersion`.
final Version _proofMachineryMovedToTesting = Version(8, 0, 0, pre: 'dev.34');

/// Whether [coreVersion] targets the kernel that keeps proof machinery in
/// `testing.dart`.
///
/// An unparsable version keeps the pre-`dev.34` shape: that is exactly what
/// this factory emitted before the split, so an unknown target degrades to the
/// behaviour that was already shipping rather than guessing a new surface.
bool _proofMachineryLivesInTesting(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= _proofMachineryMovedToTesting;
}

/// The kernel barrels [artifact]'s emitted file imports for [coreVersion], in
/// sorted order.
///
/// The storage doubles and the lease stealer are fault-injection ports: they
/// name runtime types only (`ZfaTaskStorage`, `ZfaWalRecord`, `ZfaClock`), so
/// they keep the runtime barrel on every kernel. The proof harness names proof
/// types only, so on `dev.34`+ it takes the testing barrel alone. Two
/// artifacts straddle the boundary — `refresh_cycle_proof` drives
/// `ZfaVirtualClock` but reports `ZfaClock` / `ZfaMisuseError`, and
/// `world_differential_gate` returns `ZfaDiffOutcome` over `ZfaOutboxStorage` /
/// `ZfaTaskStorage` — so they import both there.
List<String> _kernelImports(TestingArtifact artifact, String coreVersion) {
  const core = <String>[_zuraffaCoreUrl];
  if (!_proofMachineryLivesInTesting(coreVersion)) return core;
  return switch (artifact) {
    TestingArtifact.barrel => const <String>[],
    TestingArtifact.zfaProofHarness => const <String>[_zuraffaTestingUrl],
    TestingArtifact.refreshCycleProof ||
    TestingArtifact.worldDifferentialGate => const <String>[
      _zuraffaTestingUrl,
      _zuraffaCoreUrl,
    ],
    _ => core,
  };
}

/// One parameter of a storage-port method.
final class _PortParam {
  const _PortParam(
    this.name,
    this.type, {
    this.named = false,
    this.required = false,
  });

  final String name;
  final String type;
  final bool named;
  final bool required;
}

/// One method of a storage port and the delegate call it forwards to.
final class _PortMethod {
  const _PortMethod(
    this.name,
    this.returnType, {
    this.params = const <_PortParam>[],
    this.callArgs = '',
  });

  final String name;
  final String returnType;
  final List<_PortParam> params;
  final String callArgs;
}

/// One fault-injecting storage decorator: the port it wraps and its methods.
final class _PortSpec {
  const _PortSpec({
    required this.artifact,
    required this.className,
    required this.portType,
    required this.opEnum,
    required this.methods,
  });

  final TestingArtifact artifact;
  final String className;
  final String portType;
  final String opEnum;
  final List<_PortMethod> methods;
}

/// The four durable storage ports the testing axis decorates, in port order.
const List<_PortSpec> _portSpecs = <_PortSpec>[
  _PortSpec(
    artifact: TestingArtifact.faultInjectingTaskStorage,
    className: 'FaultInjectingTaskStorage',
    portType: 'ZfaTaskStorage',
    opEnum: 'ZfaTaskStorageOp',
    methods: <_PortMethod>[
      _PortMethod(
        'upsertTask',
        'Future<void>',
        params: <_PortParam>[_PortParam('record', 'ZfaTaskRecord')],
        callArgs: 'record',
      ),
      _PortMethod(
        'loadTask',
        'Future<ZfaTaskRecord?>',
        params: <_PortParam>[_PortParam('taskId', 'String')],
        callArgs: 'taskId',
      ),
      _PortMethod(
        'tryAcquire',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('candidate', 'ZfaTaskRecord'),
          _PortParam('nowMillis', 'int', named: true, required: true),
        ],
        callArgs: 'candidate, nowMillis: nowMillis',
      ),
      _PortMethod(
        'renewLease',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('taskId', 'String', named: true, required: true),
          _PortParam('ownerId', 'String', named: true, required: true),
          _PortParam(
            'newLeaseExpiresAtMillis',
            'int',
            named: true,
            required: true,
          ),
        ],
        callArgs:
            'taskId: taskId, ownerId: ownerId, '
            'newLeaseExpiresAtMillis: newLeaseExpiresAtMillis',
      ),
      _PortMethod(
        'updateTaskStatus',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('taskId', 'String'),
          _PortParam('status', 'ZfaTaskStatus'),
          _PortParam('ownerId', 'String', named: true, required: true),
        ],
        callArgs: 'taskId, status, ownerId: ownerId',
      ),
      _PortMethod('listIncompleteTasks', 'Future<List<ZfaTaskRecord>>'),
      _PortMethod(
        'listDueTasks',
        'Future<List<ZfaTaskRecord>>',
        params: <_PortParam>[_PortParam('nowMillis', 'int')],
        callArgs: 'nowMillis',
      ),
      _PortMethod(
        'recordAttempt',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('taskId', 'String', named: true, required: true),
          _PortParam('ownerId', 'String', named: true, required: true),
          _PortParam('attemptCount', 'int', named: true, required: true),
          _PortParam(
            'nextAttemptAtMillis',
            'int?',
            named: true,
            required: true,
          ),
          _PortParam(
            'lastFailure',
            'Map<String, Object?>',
            named: true,
            required: true,
          ),
          _PortParam('updatedAtMillis', 'int', named: true, required: true),
        ],
        callArgs:
            'taskId: taskId, ownerId: ownerId, attemptCount: attemptCount, '
            'nextAttemptAtMillis: nextAttemptAtMillis, '
            'lastFailure: lastFailure, updatedAtMillis: updatedAtMillis',
      ),
      _PortMethod(
        'saveCheckpoint',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('checkpoint', 'ZfaTaskCheckpoint'),
          _PortParam('ownerId', 'String', named: true, required: true),
        ],
        callArgs: 'checkpoint, ownerId: ownerId',
      ),
      _PortMethod(
        'loadCheckpoints',
        'Future<List<ZfaTaskCheckpoint>>',
        params: <_PortParam>[_PortParam('taskId', 'String')],
        callArgs: 'taskId',
      ),
      _PortMethod(
        'compactCompletedBefore',
        'Future<void>',
        params: <_PortParam>[_PortParam('maxRetainedCompleted', 'int')],
        callArgs: 'maxRetainedCompleted',
      ),
    ],
  ),
  _PortSpec(
    artifact: TestingArtifact.faultInjectingJournalStorage,
    className: 'FaultInjectingJournalStorage',
    portType: 'ZfaJournalStorage',
    opEnum: 'ZfaJournalStorageOp',
    methods: <_PortMethod>[
      _PortMethod(
        'append',
        'Future<void>',
        params: <_PortParam>[_PortParam('record', 'ZfaWalRecord')],
        callArgs: 'record',
      ),
      _PortMethod(
        'markCommitted',
        'Future<void>',
        params: <_PortParam>[
          _PortParam('recordId', 'String'),
          _PortParam('commitMetadata', 'Map<String, Object?>?', named: true),
        ],
        callArgs: 'recordId, commitMetadata: commitMetadata',
      ),
      _PortMethod('readUncommitted', 'Future<List<ZfaWalRecord>>'),
      _PortMethod('readAll', 'Future<List<ZfaWalRecord>>'),
      _PortMethod(
        'compactThrough',
        'Future<void>',
        params: <_PortParam>[_PortParam('sequenceNumber', 'int')],
        callArgs: 'sequenceNumber',
      ),
      _PortMethod('maxSequence', 'Future<int>'),
    ],
  ),
  _PortSpec(
    artifact: TestingArtifact.faultInjectingOutboxStorage,
    className: 'FaultInjectingOutboxStorage',
    portType: 'ZfaOutboxStorage',
    opEnum: 'ZfaOutboxStorageOp',
    methods: <_PortMethod>[
      _PortMethod(
        'enqueue',
        'Future<void>',
        params: <_PortParam>[_PortParam('entry', 'ZfaOutboxEntry')],
        callArgs: 'entry',
      ),
      _PortMethod(
        'upsert',
        'Future<void>',
        params: <_PortParam>[_PortParam('entry', 'ZfaOutboxEntry')],
        callArgs: 'entry',
      ),
      _PortMethod(
        'findByKey',
        'Future<ZfaOutboxEntry?>',
        params: <_PortParam>[
          _PortParam('entityType', 'String'),
          _PortParam('entityKeyWire', 'Map<String, Object?>'),
        ],
        callArgs: 'entityType, entityKeyWire',
      ),
      _PortMethod('readPending', 'Future<List<ZfaOutboxEntry>>'),
      _PortMethod(
        'readDue',
        'Future<List<ZfaOutboxEntry>>',
        params: <_PortParam>[
          _PortParam('nowMillis', 'int'),
          _PortParam('limit', 'int?', named: true),
        ],
        callArgs: 'nowMillis, limit: limit',
      ),
      _PortMethod(
        'markDelivered',
        'Future<void>',
        params: <_PortParam>[_PortParam('entryId', 'String')],
        callArgs: 'entryId',
      ),
      _PortMethod(
        'stampAttempt',
        'Future<void>',
        params: <_PortParam>[
          _PortParam('entryIds', 'Iterable<String>'),
          _PortParam('attemptDelta', 'int', named: true, required: true),
          _PortParam('nextRetryAtMillis', 'int', named: true, required: true),
          _PortParam('lastError', 'String', named: true, required: true),
        ],
        callArgs:
            'entryIds, attemptDelta: attemptDelta, '
            'nextRetryAtMillis: nextRetryAtMillis, lastError: lastError',
      ),
      _PortMethod('compactDelivered', 'Future<void>'),
      _PortMethod('loadCursor', 'Future<String?>'),
      _PortMethod(
        'saveCursor',
        'Future<void>',
        params: <_PortParam>[_PortParam('cursor', 'String')],
        callArgs: 'cursor',
      ),
      _PortMethod('clearCursor', 'Future<void>'),
    ],
  ),
  _PortSpec(
    artifact: TestingArtifact.faultInjectingIdempotencyStorage,
    className: 'FaultInjectingIdempotencyStorage',
    portType: 'ZfaIdempotencyStorage',
    opEnum: 'ZfaIdempotencyStorageOp',
    methods: <_PortMethod>[
      _PortMethod(
        'load',
        'Future<ZfaIdempotencyRecord?>',
        params: <_PortParam>[_PortParam('requestId', 'String')],
        callArgs: 'requestId',
      ),
      _PortMethod(
        'tryAcquire',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('record', 'ZfaIdempotencyRecord'),
          _PortParam('nowMillis', 'int', named: true, required: true),
        ],
        callArgs: 'record, nowMillis: nowMillis',
      ),
      _PortMethod(
        'renew',
        'Future<bool>',
        params: <_PortParam>[
          _PortParam('requestId', 'String', named: true, required: true),
          _PortParam('ownerId', 'String', named: true, required: true),
          _PortParam(
            'newLeaseExpiresAtMillis',
            'int',
            named: true,
            required: true,
          ),
        ],
        callArgs:
            'requestId: requestId, ownerId: ownerId, '
            'newLeaseExpiresAtMillis: newLeaseExpiresAtMillis',
      ),
      _PortMethod(
        'commit',
        'Future<void>',
        params: <_PortParam>[_PortParam('record', 'ZfaIdempotencyRecord')],
        callArgs: 'record',
      ),
      _PortMethod(
        'release',
        'Future<void>',
        params: <_PortParam>[
          _PortParam('requestId', 'String'),
          _PortParam('ownerId', 'String', named: true, required: true),
        ],
        callArgs: 'requestId, ownerId: ownerId',
      ),
      _PortMethod(
        'compactExpired',
        'Future<int>',
        params: <_PortParam>[
          _PortParam('beforeMillis', 'int', named: true, required: true),
        ],
        callArgs: 'beforeMillis: beforeMillis',
      ),
    ],
  ),
];
