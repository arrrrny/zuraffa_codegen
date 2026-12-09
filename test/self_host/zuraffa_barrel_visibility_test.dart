import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/barrel_factory.dart';
import 'package:zuraffa_codegen/src/self_host/zfa_layer_spec.dart';

/// Barrel symbol-visibility gate (ZFA-002 / issue #116).
///
/// The curated `lib/zuraffa.dart` must re-export an **explicit** symbol
/// allowlist and hide every compiler-only `Zfa*Descriptor` type. This test
/// parses the emitted barrel with the analyzer (AGENTS.md rule 1 — never a
/// regex over source) and asserts, structurally:
///
/// - every `export` of a `package:` source carries a `show` clause (no blanket
///   re-export that would leak the whole core surface, descriptors included);
/// - the shown set contains the curated runtime symbols, the durable runtime
///   surface the emitted bootstrap exposes, and the `zorphy_annotation`
///   archetype annotations;
/// - no shown name is a compiler-only `*Descriptor` (the structural guarantee
///   that a future `ZfaCapabilityDescriptor` added to core stays hidden). The
///   exceptions are runtime INPUT descriptors: the sealed persistence family an
///   application passes to `ZuraffaBootstrap.initialize(persistence:)`, and the
///   entity descriptor its `run` entrypoint registers.
void main() {
  final barrel = const BarrelFactory()
      .emit(spec: const ZfaLayerSpec.fromTrusted(), coreVersion: '8.0.0-dev.3')
      .single
      .content!;

  final unit = parseString(content: barrel).unit;
  final exports = unit.directives.whereType<ExportDirective>().toList();

  /// The shown names of every `package:` export, in source order.
  List<String> shownNames() => [
    for (final directive in exports)
      for (final combinator in directive.combinators)
        if (combinator is ShowCombinator)
          for (final name in combinator.shownNames) name.name,
  ];

  test(
    'every package: export carries a show allowlist (no blanket export)',
    () {
      final packageExports = exports
          .where((d) => (d.uri.stringValue ?? '').startsWith('package:'))
          .toList();
      expect(packageExports, isNotEmpty);
      for (final directive in packageExports) {
        final uri = directive.uri.stringValue;
        final hasShow = directive.combinators.any((c) => c is ShowCombinator);
        expect(
          hasShow,
          isTrue,
          reason:
              "export '$uri' must have a show clause — a blanket export "
              're-exports the whole library, descriptors included',
        );
      }
    },
  );

  test('the shown set is exactly the curated allowlist', () {
    final expected = const ZfaLayerSpec.fromTrusted().publicExports.values
        .expand((s) => s)
        .toSet();
    expect(shownNames().toSet(), expected);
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
      'HiveCePersistenceDescriptor',
      'ZorphyEntityDescriptor',
    };
    for (final name in shownNames()) {
      if (runtimeInputDescriptors.contains(name)) continue;
      expect(
        name.endsWith('Descriptor'),
        isFalse,
        reason: '$name is a compiler-only descriptor and must stay hidden',
      );
    }
  });

  test('the curated runtime + annotation symbols are all present', () {
    final shown = shownNames().toSet();
    for (final symbol in const <String>[
      'Result',
      'AppFailure',
      // The kernel failure the emitted router catches on a malformed link
      // (route_factory.dart `_redirect`), so the barrel must re-export it.
      'BoundaryViolationFailure',
      'ZfaContext',
      'ZfaSignal',
      'ZfaComputed',
      'ZfaReactionBus',
      // The kernel route decorator the emitted route surface carries (#239).
      'ZfaRoute',
      'ZfaStore',
      'ZfaQuery',
      'ZfaSyncOutbox',
      'ZfaUseCase',
      'ZfaStreamUseCase',
      // The durable runtime surface of the emitted ZuraffaBootstrap.
      'ZfaPersistenceDescriptor',
      'ZfaSupervisor',
      'ZfaTaskRegistry',
      'ZfaTaskRunner',
      'ZfaIdempotencyStore',
      'ZfaWalJournal',
      'ZfaOutboxStorage',
      'ZorphyEntity',
      'ZorphyEntityDescriptor',
      'ZorphyState',
      'ZorphyIntent',
    ]) {
      expect(shown, contains(symbol), reason: '$symbol must be re-exported');
    }
  });
}
