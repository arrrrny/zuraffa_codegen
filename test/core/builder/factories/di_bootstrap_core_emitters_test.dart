import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory core emitters', () {
    test('a kernel declaring the background scheduler port stores it on the '
        'composed root (#1166)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.52',
      );

      expect(
        source,
        contains('final ZfaBackgroundSchedulerPort? backgroundScheduler;'),
      );
    });

    test('emitBootstrap is reachable and emits the composition root', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('class ZuraffaBootstrap'));
      expect(source, contains("import 'dart:async';"));
    });

    test('the bootstrap splits into a root + facade + lifecycle parts (body '
        'moved, no duplication), wired and deterministic (#1866/#2020)', () {
      const rootPath = 'lib/src/di/zuraffa_bootstrap.dart';
      final split = const DiBootstrapFactory().emitBootstrapFiles(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.52',
        rootPath: rootPath,
      );
      final rootKey = split.keys.firstWhere(
        (k) => k.endsWith('zuraffa_bootstrap.dart') && !k.contains('lifecycle'),
      );
      final facadeKey = split.keys.firstWhere(
        (k) => k.endsWith('zuraffa_bootstrap/facade.dart'),
      );
      final partKey = split.keys.firstWhere(
        (k) => k.contains('zuraffa_bootstrap/lifecycle.dart'),
      );
      final rootSrc = split[rootKey]!;
      final facadeSrc = split[facadeKey]!;
      final partSrc = split[partKey]!;
      // wiring: root carries both part directives; each part is a partOf.
      expect(rootSrc, contains("part '"));
      expect(rootSrc, contains('zuraffa_bootstrap/lifecycle.dart'));
      expect(rootSrc, contains('zuraffa_bootstrap/facade.dart'));
      expect(facadeSrc, contains('part of'));
      expect(partSrc, contains('part of'));
      // #2020: the facade class lives in its own part; the root does not
      // declare it, so the root stays under the 450-LOC cap.
      expect(facadeSrc, contains('class ZuraffaBootstrap'));
      expect(rootSrc, isNot(contains('class ZuraffaBootstrap')));
      // #1866: the run BODY lives in the lifecycle part as the top-level
      // `_runBootstrap`; the facade's `run` forwards to it — not duplicated.
      expect(facadeSrc, contains('return _runBootstrap'));
      expect(partSrc, contains('_runBootstrap'));
      expect(facadeSrc, contains('verifyTaskRegistryCompleteness'));
      // no duplication: a deep chunk of the lifecycle body is absent from the
      // root and from the facade part.
      final bodyChunk = partSrc.split('\n').skip(40).take(15).join('\n');
      expect(rootSrc, isNot(contains(bodyChunk)));
      expect(facadeSrc, isNot(contains(bodyChunk)));
      // pure move: re-emitting is byte-identical.
      final again = const DiBootstrapFactory().emitBootstrapFiles(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.52',
        rootPath: rootPath,
      );
      expect(again, split);
      // NOTE: the fixture facade is ~689 lines (it carries a container, a
      // module and a startup report); the 450-LOC cap is asserted on the real
      // `emitCoreDi` zuraffa_core emission in the test below, not on this
      // synthetic fixture.
    });

    test('the real zuraffa_core bootstrap root is <= 450 LOC with the facade '
        'in its own part (#2020)', () {
      final ops = const DiBootstrapFactory().emitCoreDi(
        coreVersion: '8.0.0-dev.70',
      );
      final root = ops.firstWhere(
        (o) => o.path == 'lib/src/di/zuraffa_bootstrap.dart',
      );
      final facade = ops.firstWhere(
        (o) => o.path == 'lib/src/di/zuraffa_bootstrap/facade.dart',
      );
      final rootLoc = root.content!.split('\n').length;
      expect(
        rootLoc,
        lessThanOrEqualTo(450),
        reason:
            'zuraffa_bootstrap.dart root is $rootLoc LOC; #2020 caps it '
            'at 450',
      );
      // the facade class is not in the root (it moved to facade.dart, #2020)
      expect(root.content, isNot(contains('class ZuraffaBootstrap')));
      expect(facade.content, contains('class ZuraffaBootstrap'));
      // every emitted lib/src/di/ file is <= 450 LOC (zuraffa_core#575).
      for (final op in ops) {
        if (op.path.startsWith('lib/src/di/')) {
          final loc = op.content!.split('\n').length;
          expect(loc, lessThanOrEqualTo(450), reason: '${op.path} is $loc LOC');
        }
      }
    });

    test('on dev.68+ the emitted zuraffa_core bootstrap hides ZfaStartupReport '
        'from the zuraffa_core barrel (#2205)', () {
      // #2205: from dev.68 the kernel umbrella re-exports ZfaStartupReport as
      // well as the bootstrap's own declaration. The umbrella import must hide
      // it so the barrel copy is not left unhidden next to the bootstrap's own
      // (which is what made the old hide list ambiguous on dev.68+ kernels).
      final ops = const DiBootstrapFactory().emitCoreDi(
        coreVersion: '8.0.0-dev.72',
      );
      final root = ops.firstWhere(
        (o) => o.path == 'lib/src/di/zuraffa_bootstrap.dart',
      );
      final hideBlock = RegExp(
        r"import 'package:zuraffa_core/zuraffa_core\.dart'\s*hide([^;]*);",
      ).firstMatch(root.content!);
      expect(
        hideBlock,
        isNotNull,
        reason: 'dev.68+ umbrella import expected in the real bootstrap root',
      );
      expect(
        hideBlock!.group(1),
        contains('ZfaStartupReport'),
        reason:
            'the zuraffa_core umbrella import must hide ZfaStartupReport '
            '(#2205); omitting it leaves the barrel copy unhidden next to the '
            "bootstrap's own declaration",
      );
    });
  });
}
