import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_verifier.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// The self-host byte-determinism verifier (ZCG-011 / issue #45).
///
/// [SelfHostVerifier] re-emits both Layer 3 packages, hashes every file with
/// SHA-256, and diffs those hashes against the target `zuraffa` and
/// `zuraffa_flutter` checkouts. A missing file or any manual drift makes
/// [VerifyResult.ok] false and names the offending file — the signal the
/// `zfa self-host verify --strict` command turns into a non-zero exit.
void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.1',
    publicSurface: ['Result', 'ZfaContext'],
    capabilities: [
      CapabilityDescriptor(name: 'clock'),
      CapabilityDescriptor(name: 'session'),
    ],
    bridges: [WidgetBridgeDescriptor(widgetClass: 'CleanView')],
  );

  late Directory root;
  late Directory zuraffaDir;
  late Directory zuraffaFlutterDir;

  /// Writes the real emitter output into the target checkouts (the "good" tree).
  Future<void> seedGoodTree() async {
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${zuraffaDir.path}/${op.path}');
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }
    for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
      final file = File('${zuraffaFlutterDir.path}/${op.path}');
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }
    // Issue 2079: the dev-only companion travels beside the facade.
    for (final op in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
      manifest,
    )) {
      final file = File(
        '${zuraffaFlutterDir.path}/zuraffa_flutter_testing/${op.path}',
      );
      await file.parent.create(recursive: true);
      await file.writeAsString(op.content!);
    }
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('zcg_selfhost_verify_');
    zuraffaDir = Directory('${root.path}/zuraffa');
    zuraffaFlutterDir = Directory('${root.path}/zuraffa_flutter');
    await zuraffaDir.create(recursive: true);
    await zuraffaFlutterDir.create(recursive: true);
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  test('a checkout that matches the emission verifies clean', () async {
    await seedGoodTree();

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );

    expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
    expect(result.drifted, isEmpty);
  });

  group('VerifyResult', () {
    /// A verdict whose `drifted` list is NOT canonicalized, so equality has to
    /// walk it element-wise rather than take the `identical` fast path.
    VerifyResult verdict({
      bool ok = true,
      VerifyOutcome outcome = VerifyOutcome.ok,
      List<String> drifted = const <String>[],
      String? message,
    }) => VerifyResult(
      ok: ok,
      outcome: outcome,
      drifted: List<String>.of(drifted),
      message: message,
    );

    test('equality follows every field', () {
      final baseline = verdict(drifted: ['zuraffa/lib/a.dart']);

      expect(
        baseline,
        verdict(drifted: ['zuraffa/lib/a.dart']),
        reason: 'equal verdicts are equal whatever the field object identity',
      );
      expect(
        baseline.hashCode,
        verdict(drifted: ['zuraffa/lib/a.dart']).hashCode,
      );
      expect(
        baseline == verdict(ok: false, drifted: ['zuraffa/lib/a.dart']),
        isFalse,
      );
      expect(
        baseline ==
            verdict(
              outcome: VerifyOutcome.drift,
              drifted: ['zuraffa/lib/a.dart'],
            ),
        isFalse,
      );
      expect(
        baseline ==
            verdict(drifted: ['zuraffa/lib/a.dart'], message: 'refused'),
        isFalse,
      );
      expect(baseline == verdict(drifted: ['zuraffa/lib/b.dart']), isFalse);
      expect(baseline == verdict(drifted: const <String>[]), isFalse);
      expect(baseline == Object(), isFalse);
    });

    test('toString names the class of verdict', () {
      expect(verdict().toString(), 'VerifyResult(ok)');
      expect(
        verdict(
          ok: false,
          outcome: VerifyOutcome.drift,
          drifted: ['a', 'b'],
        ).toString(),
        'VerifyResult(drifted: a, b)',
      );
      expect(
        verdict(
          ok: false,
          outcome: VerifyOutcome.notV8Target,
          message: 'v7 target',
        ).toString(),
        'VerifyResult(notV8Target: v7 target)',
      );
    });
  });

  test('a missing file is reported as drift', () async {
    await seedGoodTree();
    File('${zuraffaDir.path}/lib/src/data/providers/system_clock_provider.dart')
        .deleteSync();

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );

    expect(result.ok, isFalse);
    expect(
      result.drifted,
      contains('zuraffa/lib/src/data/providers/system_clock_provider.dart'),
    );
  });

  test('a manual edit is reported as drift', () async {
    await seedGoodTree();
    final barrel = File('${zuraffaFlutterDir.path}/lib/zuraffa_flutter.dart');
    barrel.writeAsStringSync('${barrel.readAsStringSync()}\n// hand edit\n');

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );

    expect(result.ok, isFalse);
    expect(
      result.drifted,
      contains('zuraffa_flutter/lib/zuraffa_flutter.dart'),
    );
  });

  test('verification is deterministic', () async {
    await seedGoodTree();
    final a = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );
    final b = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );
    expect(a.ok, b.ok);
    expect(a.drifted, b.drifted);
  });

  test('strict mode flags an extra file the emitter never produced', () async {
    await seedGoodTree();
    File('${zuraffaDir.path}/lib/src/hand_added.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('// not emitted\n');

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
      strict: true,
    );

    expect(result.ok, isFalse);
    expect(result.drifted, contains('zuraffa/lib/src/hand_added.dart'));
  });

  test('issue #2189: strict flags a lib symlink, non-strict ignores it', () async {
    await seedGoodTree();
    // A symlink the emitter never produced: it is a Link, not a File, so the
    // old `if (entity is! File) continue;` skipped it. The strict gate must
    // report it by its own path (issue #2189).
    final target = File('${root.path}/outside-target.dart')
      ..writeAsStringSync('// outside lib/\n');
    Link('${zuraffaDir.path}/lib/src/hand_linked.dart').createSync(target.path);

    // Negative control: non-strict inspects emitted paths only, so the link
    // must not fail it — the fix is strict-scoped and leaves non-strict alone.
    final lenient = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );
    expect(lenient.ok, isTrue, reason: 'drifted: ${lenient.drifted}');
    expect(lenient.drifted, isEmpty);

    // Strict reports the symlink by its own path (the bug: it was skipped).
    final strict = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
      strict: true,
    );
    expect(strict.ok, isFalse);
    expect(strict.drifted, contains('zuraffa/lib/src/hand_linked.dart'));
  });

  test('strict mode ignores placeholder dotfiles the emitter never produced', () async {
    await seedGoodTree();
    // `arrrrny/zuraffa` ships lib/src/plugins/skeleton/models/.gitkeep (#589);
    // the emitter never produces it, but it must not fail a clean checkout.
    File('${zuraffaDir.path}/lib/src/plugins/skeleton/models/.gitkeep')
      ..createSync(recursive: true)
      ..writeAsStringSync('');

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
      strict: true,
    );

    expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
    expect(result.drifted, isEmpty);
  });

  test(
    'non-strict mode ignores an extra file the emitter never produced',
    () async {
      await seedGoodTree();
      File('${zuraffaDir.path}/lib/src/hand_added.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// not emitted\n');

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
      );

      expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
      expect(result.drifted, isEmpty);
    },
  );

  test('a v7 (non-Layer-3) target is refused before any drift diff', () async {
    // A target whose pubspec is on the v7 line can only ever produce false
    // drift against v8 output. The verifier refuses it up front — no file is
    // reported as drifted (issue #129).
    await seedGoodTree();
    for (final pubspec in [
      '${zuraffaDir.path}/pubspec.yaml',
      '${zuraffaFlutterDir.path}/pubspec.yaml',
    ]) {
      File(pubspec).writeAsStringSync(
        File(pubspec).readAsStringSync().replaceAll(
          RegExp(r'^version: .*$', multiLine: true),
          'version: 7.6.1',
        ),
      );
    }

    final result = await SelfHostVerifier().verify(
      manifest: manifest,
      zuraffaDir: zuraffaDir.path,
      zuraffaFlutterDir: zuraffaFlutterDir.path,
    );

    expect(result.ok, isFalse);
    expect(result.drifted, isEmpty);
  });

  /// `--axes` grading (issue #201): the verifier grades the **stated** subset,
  /// so a per-axis pin move can verify only the axis it moved.
  group('SelfHostVerifier --axes selection', () {
    /// Writes the emission of [axes] into the target checkouts.
    Future<void> seedSelected(Set<SelfHostAxis> axes) async {
      for (final op in ZuraffaPackageEmitter().emit(manifest, axes: axes)) {
        final file = File('${zuraffaDir.path}/${op.path}');
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
      for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
        final file = File('${zuraffaFlutterDir.path}/${op.path}');
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
      // Issue 2079: the dev-only companion travels beside the facade.
      for (final op
          in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
            manifest,
          )) {
        final file = File(
          '${zuraffaFlutterDir.path}/zuraffa_flutter_testing/${op.path}',
        );
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
    }

    const capabilityOnly = <SelfHostAxis>{SelfHostAxis.capability};

    test('a matching subset emit verifies clean', () async {
      await seedSelected(capabilityOnly);

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        axes: capabilityOnly,
      );

      expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
      expect(result.outcome, VerifyOutcome.ok);
    });

    test('an edited file of the selected axis is drift', () async {
      await seedSelected(capabilityOnly);
      File(
        '${zuraffaDir.path}/lib/src/data/providers/system_clock_provider.dart',
      ).writeAsStringSync('// manual edit\n');

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        axes: capabilityOnly,
      );

      expect(result.ok, isFalse);
      expect(result.outcome, VerifyOutcome.drift);
      expect(result.drifted, <String>[
        'zuraffa/lib/src/data/providers/system_clock_provider.dart',
      ]);
    });

    test('a missing file of the selected axis is drift', () async {
      await seedSelected(capabilityOnly);
      File(
        '${zuraffaDir.path}/lib/src/data/providers/system_clock_provider.dart',
      ).deleteSync();

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        axes: capabilityOnly,
      );

      expect(result.ok, isFalse);
      expect(
        result.drifted,
        contains('zuraffa/lib/src/data/providers/system_clock_provider.dart'),
      );
    });

    test('a file of an unselected axis is neither expected nor drift', () async {
      await seedSelected(capabilityOnly);
      // A persistence file left in the checkout by the previous pin: strict
      // mode must not call it drift, and must not expect it either.
      final persistence = File(
        '${zuraffaDir.path}/lib/src/persistence/in_memory_store_datasource.dart',
      );
      await persistence.parent.create(recursive: true);
      persistence.writeAsStringSync('// an axis this run does not grade\n');

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        axes: capabilityOnly,
      );

      expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
      expect(
        result.drifted,
        isNot(
          contains(
            'zuraffa/lib/src/persistence/in_memory_store_datasource.dart',
          ),
        ),
      );
    });

    test('a hand-added file is still drift under a subset selection', () async {
      await seedSelected(capabilityOnly);
      File('${zuraffaDir.path}/lib/src/hand_added.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// not emitted\n');

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        axes: capabilityOnly,
      );

      expect(result.ok, isFalse);
      expect(result.drifted, contains('zuraffa/lib/src/hand_added.dart'));
    });

    test('an absent selection keeps the whole-tree contract', () async {
      // No `--axes`: the subset tree is missing four axes, so every one of
      // their files is expected-and-missing drift (today's contract).
      await seedSelected(capabilityOnly);

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
      );

      expect(result.ok, isFalse);
      expect(
        result.drifted,
        contains('zuraffa/lib/src/persistence/in_memory_store_datasource.dart'),
      );
    });
  });

  /// `--persistence` grading (zuraffa_codegen#619): a backend outside the
  /// stated selection is neither expected nor drift, exactly like an
  /// unselected axis.
  group('SelfHostVerifier --persistence selection', () {
    const withoutSqlite = <PersistenceMechanism>[
      PersistenceMechanism.inMemory,
      PersistenceMechanism.fileWal,
    ];

    Future<void> seed(List<PersistenceMechanism> mechanisms) async {
      for (final op in ZuraffaPackageEmitter().emit(
        manifest,
        persistenceMechanisms: mechanisms,
      )) {
        final file = File('${zuraffaDir.path}/${op.path}');
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
      for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
        final file = File('${zuraffaFlutterDir.path}/${op.path}');
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
      // Issue 2079: the dev-only companion travels beside the facade.
      for (final op
          in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
            manifest,
          )) {
        final file = File(
          '${zuraffaFlutterDir.path}/zuraffa_flutter_testing/${op.path}',
        );
        await file.parent.create(recursive: true);
        await file.writeAsString(op.content!);
      }
    }

    test('a matching narrowed emit verifies clean', () async {
      await seed(withoutSqlite);

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        persistenceMechanisms: withoutSqlite,
      );

      expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
    });

    test('strict tolerates a leftover backend outside the selection', () async {
      await seed(withoutSqlite);
      // A file the previous all-backend emission left behind.
      final sqlite = {
        for (final op in ZuraffaPackageEmitter().emit(manifest))
          op.path: op.content!,
      }['lib/src/persistence/sqlite_store_datasource.dart']!;
      final leftover = File(
        '${zuraffaDir.path}/lib/src/persistence/sqlite_store_datasource.dart',
      );
      await leftover.parent.create(recursive: true);
      await leftover.writeAsString(sqlite);

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
        persistenceMechanisms: withoutSqlite,
      );

      expect(result.ok, isTrue, reason: 'drifted: ${result.drifted}');
    });

    test('a backend file missing from the selection is drift', () async {
      await seed(withoutSqlite);
      File(
        '${zuraffaDir.path}/lib/src/persistence/in_memory_store_datasource.dart',
      ).deleteSync();

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        persistenceMechanisms: withoutSqlite,
      );

      expect(result.ok, isFalse);
      expect(
        result.drifted,
        contains('zuraffa/lib/src/persistence/in_memory_store_datasource.dart'),
      );
    });
  });

  group('issue #2058 quoted version (ZfaPubspec, not a line scan)', () {
    test(
      'a quoted version: "8.0.0-dev.1" is a v8 target, not refused',
      () async {
        await seedGoodTree();
        // Quote the version line the emitter writes unquoted — the shape an
        // editor or Windows tooling produces. The raw line scanner read `"8` as
        // the major and refused a valid v8 tree as non-v8 (issue #2058).
        for (final pubspec in [
          '${zuraffaDir.path}/pubspec.yaml',
          '${zuraffaFlutterDir.path}/pubspec.yaml',
        ]) {
          File(pubspec).writeAsStringSync(
            File(pubspec).readAsStringSync().replaceFirst(
              RegExp(r'^version: .*$', multiLine: true),
              'version: "8.0.0-dev.1"',
            ),
          );
        }

        final result = await SelfHostVerifier().verify(
          manifest: manifest,
          zuraffaDir: zuraffaDir.path,
          zuraffaFlutterDir: zuraffaFlutterDir.path,
        );

        // The quoted version must not refuse the tree as non-v8. The expected
        // drift is the two byte-edited pubspecs themselves; the assertion that
        // matters is the outcome — drift, not notV8Target.
        expect(result.outcome, isNot(VerifyOutcome.notV8Target));
        expect(result.drifted, contains('zuraffa/pubspec.yaml'));
        expect(result.drifted, contains('zuraffa_flutter/pubspec.yaml'));
      },
    );
  });

  group('issue #2058 POSIX path normalization (Windows separators)', () {
    test('strict mode reports an extra lib file with POSIX separators, not a backslash', () async {
      await seedGoodTree();
      // Simulate the Windows separator on POSIX: a hand-added file whose
      // name carries a backslash. The strict gate must report it with POSIX
      // '/'; the raw p.relative kept the separator and flagged a key the
      // emitter's POSIX keys never match (issue #2058).
      File('${zuraffaDir.path}/lib/src/hand\\added.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// not emitted\n');

      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir.path,
        zuraffaFlutterDir: zuraffaFlutterDir.path,
        strict: true,
      );

      expect(result.ok, isFalse);
      expect(result.drifted, contains('zuraffa/lib/src/hand/added.dart'));
      expect(result.drifted, isNot(contains(contains(r'\'))));
    });
  });
}
