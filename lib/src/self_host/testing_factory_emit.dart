part of 'testing_factory.dart';

extension TestingFactoryEmit on TestingFactory {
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
}
