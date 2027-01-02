import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/self_host/barrel_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart';

/// Barrel symbol-visibility gate (ZFA-002 / issue #116, #553).
///
/// The `lib/zuraffa.dart` barrel is parsed with the analyzer (AGENTS.md rule 1
/// — never a regex over source) and asserted structurally:
///
/// - the kernel's runtime and durable barrels are re-exported, and the
///   umbrella barrel is never exported wholesale;
/// - the runtime export hides exactly the compiler-only `Zfa*Descriptor`
///   specs, so every other kernel symbol is reachable;
/// - test-only harness symbols are neither shown nor left unhidden;
/// - `ZfaSignalLeakDetector` stays reachable (Oracle Guardrail 1).
void main() {
  final barrel = const BarrelFactory()
      .emit(spec: const ZfaLayerSpec.fromTrusted(), coreVersion: '8.0.0-dev.3')
      .single
      .content!;

  final unit = parseString(content: barrel).unit;
  final exports = unit.directives.whereType<ExportDirective>().toList();

  /// The export of the library [uri], or `null`.
  ExportDirective? exportOf(String uri) {
    for (final directive in exports) {
      if (directive.uri.stringValue == uri) return directive;
    }
    return null;
  }

  /// The names of [directive]'s [ShowCombinator]s.
  Set<String> shown(ExportDirective? directive) => <String>{
    for (final combinator in directive?.combinators ?? const <Combinator>[])
      if (combinator is ShowCombinator)
        for (final name in combinator.shownNames) name.name,
  };

  /// The names of [directive]'s [HideCombinator]s.
  Set<String> hidden(ExportDirective? directive) => <String>{
    for (final combinator in directive?.combinators ?? const <Combinator>[])
      if (combinator is HideCombinator)
        for (final name in combinator.hiddenNames) name.name,
  };

  final runtime = exportOf('package:zuraffa_core/runtime.dart');
  final durable = exportOf('package:zuraffa_core/durable.dart');
  final annotations = exportOf(
    'package:zorphy_annotation/zorphy_annotation.dart',
  );

  test('re-exports the kernel runtime and durable barrels', () {
    expect(runtime, isNotNull);
    expect(durable, isNotNull);
  });

  test('never exports the umbrella kernel barrel wholesale', () {
    expect(exportOf('package:zuraffa_core/zuraffa_core.dart'), isNull);
  });

  test('the runtime export hides exactly the compiler-only descriptors', () {
    expect(hidden(runtime), <String>{
      'ZfaCapabilityDescriptor',
      'ZfaDiBootstrapDescriptor',
      'ZfaLinkDescriptor',
      'ZfaWidgetBridgeDescriptor',
    });
    expect(shown(runtime), isEmpty);
  });

  test('the durable export is full (no combinators)', () {
    expect(durable!.combinators, isEmpty);
  });

  test('the annotation export is the curated show allowlist', () {
    final spec = const ZfaLayerSpec.fromTrusted();
    expect(
      shown(annotations),
      spec.publicExports[SpecUrls.zorphyAnnotation]!.toSet(),
    );
  });

  test('no compiler-only *Descriptor type is re-exported', () {
    // Runtime INPUT descriptors are the exception, not compiler-only surface:
    // the persistence family (`initialize(persistence:)`) and the entity
    // descriptor `run` takes. Every other *Descriptor stays hidden.
    const runtimeInputDescriptors = <String>{
      'ZfaPersistenceDescriptor',
      'FileWalPersistenceDescriptor',
      'SqlitePersistenceDescriptor',
      'InMemoryPersistenceDescriptor',
      'ZorphyEntityDescriptor',
    };
    for (final name in shown(annotations)) {
      if (runtimeInputDescriptors.contains(name)) continue;
      expect(
        name.endsWith('Descriptor'),
        isFalse,
        reason: '$name is a compiler-only descriptor and must stay hidden',
      );
    }
    for (final name in hidden(runtime)) {
      expect(name.endsWith('Descriptor'), isTrue);
    }
  });

  test('Oracle Guardrail 1: ZfaSignalLeakDetector stays reachable', () {
    expect(hidden(runtime), isNot(contains('ZfaSignalLeakDetector')));
  });

  test('test-only harnesses are absent from the runtime barrel', () {
    // They live in zuraffa_testing.dart only (the kernel testing barrel).
    for (final name in const <String>[
      'ZfaVirtualClock',
      'ZfaProofHarness',
      'ZfaProofSuite',
      'ZfaBoundaryFuzzRunner',
      'ZfaWorldDifferentialGate',
      'ZfaSeededMutant',
      'FaultInjectingStoreAdapter',
    ]) {
      expect(
        hidden(runtime),
        isNot(contains(name)),
        reason: '$name is test-only and must not be named by the barrel',
      );
      expect(shown(annotations), isNot(contains(name)));
    }
  });
}
