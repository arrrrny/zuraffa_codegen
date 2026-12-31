// zci-manifest-check: ignore-file — re-emit regression test — pins the real
// zuraffa_core DI re-emit acceptance (#2034) that the #2021 caps test does not
// cover: the bootstrap's full part structure on the REAL core and the
// determinism of the full emission (no hand edits / reproducible output).
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

/// The real zuraffa_core emission, keyed by path.
Map<String, String> emitCore() {
  final ops = const DiBootstrapFactory().emitCoreDi(
    coreVersion: '8.0.0-dev.72',
  );
  return {for (final op in ops) op.path: op.content!};
}

void main() {
  group('DiBootstrapFactory real zuraffa_core re-emit (#2034)', () {
    test('the bootstrap split is complete on the real core: root carries both '
        'part directives and declares no facade class, the facade part holds '
        'the class and forwards to _runBootstrap, the lifecycle part holds '
        '_runBootstrap (#1866/#2020)', () {
      final files = emitCore();
      final root = files['lib/src/di/zuraffa_bootstrap.dart']!;
      final facade = files['lib/src/di/zuraffa_bootstrap/facade.dart']!;
      final lifecycle = files['lib/src/di/zuraffa_bootstrap/lifecycle.dart']!;

      // the root wires both parts and declares no facade class of its own
      expect(root, contains("part 'zuraffa_bootstrap/facade.dart'"));
      expect(root, contains("part 'zuraffa_bootstrap/lifecycle.dart'"));
      expect(root, isNot(contains('class ZuraffaBootstrap')));

      // the facade part is a partOf of the root and owns the facade class
      expect(facade, contains('part of'));
      expect(facade, contains('class ZuraffaBootstrap'));
      expect(facade, contains('return _runBootstrap'));

      // the lifecycle part is a partOf of the root and owns the run body
      expect(lifecycle, contains('part of'));
      expect(lifecycle, contains('_runBootstrap'));
    });

    test('the full zuraffa_core re-emit is deterministic: two consecutive '
        'emissions are byte-identical, so the tree needs no hand edits '
        '(AGENTS.md determinism rule)', () {
      final first = emitCore();
      final second = emitCore();
      expect(second.keys, first.keys);
      for (final path in first.keys) {
        expect(
          second[path],
          first[path],
          reason:
              're-emit of $path is not byte-identical — the emitter is '
              'not deterministic',
        );
      }
    });

    test('every emitted zuraffa_core lib/src/di/ file is <= 450 LOC '
        '(zuraffa_core#575) at the current target', () {
      final files = emitCore();
      final diFiles = files.keys.where((p) => p.startsWith('lib/src/di/'));
      expect(diFiles, isNotEmpty);
      for (final path in diFiles) {
        final loc = files[path]!.split('\n').length;
        expect(
          loc,
          lessThanOrEqualTo(450),
          reason:
              '$path is $loc LOC; zuraffa_core#575 caps lib/src/di/ at '
              '450',
        );
      }
    });
  });
}
