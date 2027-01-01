part of 'testing_factory.dart';

extension TestingFactoryEmit on TestingFactory {
  List<FileOperation> emit({
    required core.ZfaLayerSpec spec,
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
    TestingArtifact.xrayMatchers => 'lib/src/testing/xray_matchers.dart',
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
    // A file of top-level helpers and matchers, not one class.
    TestingArtifact.xrayMatchers => null,
  };

  /// Emits one testing file for [artifact].
  String _emitArtifact(
    core.ZfaTestingContract contract,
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
      if (artifact == TestingArtifact.xrayMatchers) {
        lib.body.addAll(_xrayMatcherMembers());
        return;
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
    core.ZfaTestingContract contract,
    TestingArtifact artifact,
  ) {
    if (artifact == TestingArtifact.zfaProofHarness) {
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
    } else if (artifact == TestingArtifact.worldDifferentialGate) {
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
    } else if (artifact == TestingArtifact.faultInjectingDatasource) {
      b
        ..constructors.add(Constructor((c) => c..constant = true))
        ..methods.add(
          _faultableOpsGetter(
            'The store operations a fault can be armed for, in '
            'declaration order.',
          ),
        );
    } else if (artifact == TestingArtifact.faultInjectingProvider) {
      b
        ..constructors.add(Constructor((c) => c..constant = true))
        ..methods.add(
          _faultableOpsGetter(
            'The store operations a provider fault can target, in '
            'declaration order.',
          ),
        );
    }
  }

  /// A named, defaulted `bool` constructor parameter sourced from the contract.

  /// The `ext.zuraffa.*` assertion matchers and extension query helpers.
  ///
  /// The generated app owns its X-Ray client (`lib/src/xray/…`) because the
  /// probe set is per app, but a widget/X-Ray E2E test needs the vocabulary
  /// itself: which extension a probe is registered as, whether a describe
  /// answer is coherent with the tree it accompanies, and whether a rendered
  /// tree matches an expected shape. These helpers are dependency-free on
  /// purpose (the facade's testing barrel never imports `package:test`), so a
  /// test composes them with its own `expect`.
  List<Spec> _xrayMatcherMembers() => <Spec>[
    cb.Field(
      (f) => f
        ..name = 'xrayExtensionPrefix'
        ..modifier = FieldModifier.constant
        ..type = refer('String')
        ..assignment = literalString('ext.zuraffa.').code
        ..docs.add(
          '/// The prefix every X-Ray VM-service extension is registered\n'
          '/// under: the suffix is the probe\'s extension name.',
        ),
    ),
    Method(
      (m) => m
        ..name = 'isXrayExtension'
        ..returns = refer('bool')
        ..requiredParameters.add(_matcherParam('name', 'Object?'))
        ..docs.add('/// Whether [name] is an X-Ray VM-service extension.')
        ..body = const Code(
          'return name is String && name.startsWith(xrayExtensionPrefix);',
        ),
    ),
    Method(
      (m) => m
        ..name = 'xrayExtensionOf'
        ..returns = refer('String?')
        ..requiredParameters.addAll([
          _matcherParam('probe', 'String'),
          _matcherParam('probeToExtension', 'Map<String, String>'),
        ])
        ..docs.add(
          '/// The `ext.zuraffa.*` extension registered for [probe], or\n'
          '/// `null` when the app exposes none.\n'
          '///\n'
          '/// [probeToExtension] is the generated probe table (probe name to\n'
          '/// extension suffix), so a helper never hardcodes a probe.',
        )
        ..body = Code(
          'final extension = probeToExtension[probe];\n'
          "return extension == null ? null : '\$xrayExtensionPrefix\$extension';",
        ),
    ),
    Method(
      (m) => m
        ..name = 'xrayExtensions'
        ..returns = refer('List<String>')
        ..requiredParameters.add(
          _matcherParam('registered', 'Iterable<String>'),
        )
        ..docs.add(
          '/// Every `ext.zuraffa.*` extension in [registered], sorted and\n'
          '/// deduplicated, so an assertion compares a stable list.',
        )
        ..body = const Code(
          'final matched = <String>{\n'
          '  for (final name in registered)\n'
          '    if (isXrayExtension(name)) name,\n'
          '}.toList()\n'
          '  ..sort();\n'
          'return List<String>.unmodifiable(matched);',
        ),
    ),
    Method(
      (m) => m
        ..name = 'expectXrayCoherent'
        ..returns = refer('void')
        ..requiredParameters.add(
          _matcherParam('describe', 'Map<String, Object?>'),
        )
        ..optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'tree'
              ..named = true
              ..type = refer('Map<String, Object?>?'),
          ),
        )
        ..docs.add(
          '/// Asserts the X-Ray answers are coherent.\n'
          '///\n'
          '/// [describe] is the decoded `ext.zuraffa.describe` answer and\n'
          '/// [tree] the decoded `ext.zuraffa.tree` answer when the test\n'
          '/// queried it. The checks are the contract an X-Ray E2E test\n'
          '/// relies on: `route` and `path` are absolute, `storeTypes` /\n'
          '/// `intents` / `streams` are lists of unique non-empty names, `ui`\n'
          '/// is a bool, and a tree is answered only when a hook is attached\n'
          '/// and carries either the rendered tree or a structured failure.\n'
          '///\n'
          '/// An incoherent answer fails with the kernel\'s typed\n'
          '/// [AppFailure], never a raw exception.',
        )
        ..body = const Code(
          "final route = describe['route'];\n"
          "if (route is! String || !route.startsWith('/')) {\n"
          "  throw _xrayIncoherent('X-Ray describe.route is not an absolute path: \$route');\n"
          '}\n'
          "final path = describe['path'];\n"
          "if (path is! String || !path.startsWith('/')) {\n"
          "  throw _xrayIncoherent('X-Ray describe.path is not an absolute path: \$path');\n"
          '}\n'
          "for (final field in const <String>['storeTypes', 'intents', 'streams']) {\n"
          '  final value = describe[field];\n'
          '  if (value is! List) {\n'
          "    throw _xrayIncoherent('X-Ray describe.\$field is not a list: \$value');\n"
          '  }\n'
          '  final seen = <Object?>{};\n'
          '  for (final name in value) {\n'
          '    if (name is! String || name.isEmpty) {\n'
          "      throw _xrayIncoherent('X-Ray describe.\$field carries a non-name: \$name');\n"
          '    }\n'
          '    if (!seen.add(name)) {\n'
          "      throw _xrayIncoherent('X-Ray describe.\$field repeats \"\$name\"');\n"
          '    }\n'
          '  }\n'
          '}\n'
          "final ui = describe['ui'];\n"
          'if (ui is! bool) {\n'
          "  throw _xrayIncoherent('X-Ray describe.ui is not a bool: \$ui');\n"
          '}\n'
          'if (tree == null) {\n'
          '  return;\n'
          '}\n'
          'if (!ui) {\n'
          "  throw _xrayIncoherent('X-Ray tree was answered while describe.ui is false');\n"
          '}\n'
          "if (tree['tree'] is! Map && tree['failure'] is! Map) {\n"
          '  throw _xrayIncoherent(\n'
          "    'X-Ray tree answer carries neither a tree nor a failure: \$tree',\n"
          '  );\n'
          '}',
        ),
    ),
    Method(
      (m) => m
        ..name = '_xrayIncoherent'
        ..returns = refer('AppFailure')
        ..requiredParameters.add(_matcherParam('message', 'String'))
        ..body = const Code(
          'return AppFailure.boundaryViolation(\n'
          '  message: message,\n'
          '  violations: const [],\n'
          "  code: 'xray.describe.incoherent',\n"
          ');',
        ),
    ),
    Method(
      (m) => m
        ..name = 'matchesXrayUiTree'
        ..returns = refer('bool')
        ..requiredParameters.addAll([
          _matcherParam('actual', 'Object?'),
          _matcherParam('expected', 'Map<String, Object?>'),
        ])
        ..docs.add(
          '/// Whether [actual] matches [expected] as an X-Ray UI tree.\n'
          '///\n'
          '/// A map matches when every key [expected] names is present in\n'
          '/// [actual] and its value matches recursively; extra keys in\n'
          '/// [actual] are allowed, because a rendered tree carries runtime\n'
          '/// detail an expectation cannot know. A list matches element-wise\n'
          '/// with equal length, and anything else matches by `==`.',
        )
        ..body = const Code('return _xrayMatches(actual, expected);'),
    ),
    Method(
      (m) => m
        ..name = '_xrayMatches'
        ..returns = refer('bool')
        ..requiredParameters.addAll([
          _matcherParam('actual', 'Object?'),
          _matcherParam('expected', 'Object?'),
        ])
        ..body = const Code(
          'if (expected is Map) {\n'
          '  if (actual is! Map) return false;\n'
          '  for (final entry in expected.entries) {\n'
          '    if (!actual.containsKey(entry.key)) return false;\n'
          '    if (!_xrayMatches(actual[entry.key], entry.value)) return false;\n'
          '  }\n'
          '  return true;\n'
          '}\n'
          'if (expected is List) {\n'
          '  if (actual is! List || actual.length != expected.length) return false;\n'
          '  for (var index = 0; index < expected.length; index++) {\n'
          '    if (!_xrayMatches(actual[index], expected[index])) return false;\n'
          '  }\n'
          '  return true;\n'
          '}\n'
          'return actual == expected;',
        ),
    ),
  ];

  /// One positional parameter of an emitted X-Ray helper.
  Parameter _matcherParam(String name, String type) => Parameter(
    (p) => p
      ..name = name
      ..type = refer(type),
  );
}
