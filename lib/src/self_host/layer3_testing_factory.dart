/// The Layer 3 testing-axis factory (ZCG-011 / issue #107).
///
/// [Layer3TestingFactory] consumes [ZfaLayerSpec.testingContract] and emits the
/// `zuraffa_testing.dart` barrel plus the four testing support files for
/// Layer 3 (`package:zuraffa`):
/// - `lib/zuraffa_testing.dart`
/// - `lib/src/testing/zfa_proof_harness.dart`
/// - `lib/src/testing/world_differential_gate.dart`
/// - `lib/src/testing/fault_injecting_datasource.dart`
/// - `lib/src/testing/fault_injecting_provider.dart`
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and every emitted file imports only the published
/// `package:zuraffa_core` surface it consumes — no cross-factory imports (leaf
/// axis), so the output resolves compiles-clean against pub.dev.
library;

import 'package:code_builder/code_builder.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The testing artifacts Layer 3 emits (plus the barrel).
enum Layer3TestingArtifact {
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
}

/// The deterministic Layer 3 testing factory (ZCG-011 / issue #107).
final class Layer3TestingFactory {
  /// Creates a testing factory.
  const Layer3TestingFactory();

  /// Plans the testing files in sorted path order.
  List<FileOperation> emit({
    required ZfaLayerSpec spec,
    required String coreVersion,
    List<Layer3TestingArtifact> artifacts = Layer3TestingArtifact.values,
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
  String _pathFor(Layer3TestingArtifact artifact) => switch (artifact) {
    Layer3TestingArtifact.barrel => 'lib/zuraffa_testing.dart',
    Layer3TestingArtifact.zfaProofHarness =>
      'lib/src/testing/zfa_proof_harness.dart',
    Layer3TestingArtifact.worldDifferentialGate =>
      'lib/src/testing/world_differential_gate.dart',
    Layer3TestingArtifact.faultInjectingDatasource =>
      'lib/src/testing/fault_injecting_datasource.dart',
    Layer3TestingArtifact.faultInjectingProvider =>
      'lib/src/testing/fault_injecting_provider.dart',
  };

  /// The class name for [artifact] (`null` for the barrel).
  String? _className(Layer3TestingArtifact artifact) => switch (artifact) {
    Layer3TestingArtifact.barrel => null,
    Layer3TestingArtifact.zfaProofHarness => 'ZfaProofHarnessBuilder',
    Layer3TestingArtifact.worldDifferentialGate => 'WorldDifferentialGate',
    Layer3TestingArtifact.faultInjectingDatasource =>
      'FaultInjectingDataSource',
    Layer3TestingArtifact.faultInjectingProvider => 'FaultInjectingProvider',
  };

  /// Emits one testing file for [artifact].
  String _emitArtifact(
    ZfaTestingContract contract,
    String coreVersion,
    Layer3TestingArtifact artifact,
  ) {
    final spec = Library((lib) {
      if (artifact == Layer3TestingArtifact.barrel) {
        for (final target in _barrelTargets) {
          lib.directives.add(Directive.export(target));
        }
        return;
      }
      lib.directives.add(Directive.import(_zuraffaCoreUrl));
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
    Layer3TestingArtifact artifact,
  ) {
    switch (artifact) {
      case Layer3TestingArtifact.barrel:
        break;
      case Layer3TestingArtifact.zfaProofHarness:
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
      case Layer3TestingArtifact.worldDifferentialGate:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..fields.add(_worldsField())
          ..methods.addAll([
            _runMethod(),
            _isParityMethod(),
            _deepEqualsMethod(),
          ]);
      case Layer3TestingArtifact.faultInjectingDatasource:
        b
          ..constructors.add(Constructor((c) => c..constant = true))
          ..methods.add(
            _faultableOpsGetter(
              'The store operations a fault can be armed for, in '
              'declaration order.',
            ),
          );
      case Layer3TestingArtifact.faultInjectingProvider:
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

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}

/// The barrel's re-export targets, in sorted order.
const List<String> _barrelTargets = <String>[
  'src/testing/fault_injecting_datasource.dart',
  'src/testing/fault_injecting_provider.dart',
  'src/testing/world_differential_gate.dart',
  'src/testing/zfa_proof_harness.dart',
];

const String _zuraffaCoreUrl = 'package:zuraffa_core/zuraffa_core.dart';
