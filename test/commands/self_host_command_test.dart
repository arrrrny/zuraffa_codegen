import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/commands/self_host_command.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';

import '../support/file_matchers.dart';

/// The `zfa self-host` command (ZCG-011 / issue #45).
///
/// `emit` writes the deterministic Layer 3 packages; `verify` re-emits and
/// diffs them, exiting non-zero (the repo's drift code) on any manual drift.
/// Both subcommands take explicit target directories so the command is a pure
/// function of its arguments and the resolved manifest.
void main() {
  late Directory root;
  late String barrel;
  late Directory zuraffaDir;
  late Directory flutterDir;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('zcg_self_host_cmd_');
    barrel = '${root.path}/core_barrel.dart';
    File(barrel)
        .writeAsStringSync("export 'core.dart' show Result, ZfaContext;\n");
    File('${root.path}/core.dart')
        .writeAsStringSync('class Result {}\nclass ZfaContext {}\n');
    zuraffaDir = Directory('${root.path}/out/zuraffa');
    flutterDir = Directory('${root.path}/out/zuraffa_flutter');
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  Future<int> run(List<String> args) {
    final out = StringBuffer();
    final err = StringBuffer();
    return selfHostCommand(coreBarrelPath: barrel)
        .run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
  }

  /// Runs [args] and returns the exit code alongside captured stdout/stderr.
  Future<(int, String, String)> runCaptured(List<String> args) async {
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await selfHostCommand(coreBarrelPath: barrel)
        .run(args, CliRunContext(stdout: out, stderr: err, cwd: root.path));
    return (code, out.toString(), err.toString());
  }

  test('emit writes both packages and succeeds', () async {
    final code = await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
    expect(File('${zuraffaDir.path}/pubspec.yaml'), isFile);
    expect(File('${zuraffaDir.path}/lib/zuraffa.dart'), isFile);
    expect(File('${flutterDir.path}/lib/zuraffa_flutter.dart'), isFile);
  });

  test('verify succeeds on a freshly emitted tree', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test('verify exits non-zero (drift) on a manual edit', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    final barrelFile = File('${zuraffaDir.path}/lib/zuraffa.dart');
    barrelFile.writeAsStringSync(
      '${barrelFile.readAsStringSync()}\n// drift\n',
    );

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, isNot(ExitProtocol.success));
    expect(code, ExitProtocol.drift);
  });

  test('verify --strict succeeds on a freshly emitted tree', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    final code = await run([
      'verify',
      '--strict',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test(
    'verify --strict exits drift on an extra file under target lib/',
    () async {
      await run([
        'emit',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);
      // A hand-added file the emitter never produces.
      File('${zuraffaDir.path}/lib/src/hand_added.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('// not emitted\n');

      final (code, _, err) = await runCaptured([
        'verify',
        '--strict',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(code, ExitProtocol.drift);
      // Pin the user-facing drift output: the offending path is named.
      expect(err, contains('hand_added.dart'));
    },
  );

  test('plain verify ignores an extra file under target lib/', () async {
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    File('${zuraffaDir.path}/lib/src/hand_added.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('// not emitted\n');

    final code = await run([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.success);
  });

  test(
    '--persistence narrows the emitted backends and verifies strictly',
    () async {
      // Hive is permanently out of scope (ZFA013, #79 ruling Q27), so the
      // narrowable set is exactly the mechanisms the emitter can write.
      const selection = 'in_memory,file_wal';
      await run([
        'emit',
        '--persistence',
        selection,
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(
        File(
          '${zuraffaDir.path}/lib/src/persistence/sqlite_store_datasource.dart',
        ).existsSync(),
        isFalse,
      );
      expect(
        File(
          '${zuraffaDir.path}/lib/src/infrastructure/durable/'
          'sqlite_durable_storage.dart',
        ).existsSync(),
        isFalse,
      );

      final code = await run([
        'verify',
        '--strict',
        '--persistence',
        selection,
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(code, ExitProtocol.success);
    },
  );

  test('an unknown persistence backend is a usage error', () async {
    final err = StringBuffer();
    final runner = CliRunner()..add(selfHostCommand(coreBarrelPath: barrel));
    final code = await runner.run(
      [
        'self-host',
        'emit',
        '--persistence',
        'sqlite,redis',
        '--zuraffa',
        zuraffaDir.path,
      ],
      out: StringBuffer(),
      err: err,
    );

    expect(code, ExitProtocol.usage);
    expect(err.toString(), contains('unknown persistence backend "redis"'));
  });

  test('verify --help documents --strict and --persistence', () async {
    final out = StringBuffer();
    final code = await selfHostCommand(coreBarrelPath: barrel).run([
      'verify',
      '--help',
    ], CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path));

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('--strict'));
    expect(out.toString(), contains('--persistence'));
  });

  test('verify exits usage (2) on a non-Layer-3 (v7) target', () async {
    // Emit a real tree, then stamp the target pubspecs with a v7 version: the
    // target is not a v8 Layer 3 checkout, so verify refuses with usage (2)
    // instead of reporting permanent false drift (issue #129).
    await run([
      'emit',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);
    for (final pubspec in [
      '${zuraffaDir.path}/pubspec.yaml',
      '${flutterDir.path}/pubspec.yaml',
    ]) {
      File(pubspec).writeAsStringSync(
        File(pubspec).readAsStringSync().replaceAll(
          RegExp(r'^version: .*$', multiLine: true),
          'version: 7.6.1',
        ),
      );
    }

    final (code, _, err) = await runCaptured([
      'verify',
      '--zuraffa',
      zuraffaDir.path,
      '--zuraffa-flutter',
      flutterDir.path,
    ]);

    expect(code, ExitProtocol.usage);
    expect(err, contains('not a v8 Layer 3'));
  });

  test('an unknown subcommand is a usage error', () async {
    final code = await run(['frobnicate']);
    expect(code, ExitProtocol.usage);
  });

  test('a stray positional is rejected as an unexpected argument', () async {
    final err = StringBuffer();
    // Grammar errors throw CliUsageException, which the CliRunner funnel
    // renders with the standard per-command `--> fix:` line (issue #134
    // review) — drive the real entrypoint, not the command body directly.
    final runner = CliRunner()..add(selfHostCommand(coreBarrelPath: barrel));
    final code = await runner.run(
      ['self-host', 'emit', 'extra'],
      out: StringBuffer(),
      err: err,
    );

    expect(code, ExitProtocol.usage);
    expect(err.toString(), contains('does not take any arguments'));
  });

  test('the --flag=value form is accepted', () async {
    final code = await run([
      'emit',
      '--zuraffa=${zuraffaDir.path}',
      '--zuraffa-flutter=${flutterDir.path}',
    ]);

    expect(code, ExitProtocol.success);
    expect(File('${zuraffaDir.path}/lib/zuraffa.dart'), isFile);
  });

  group('--axes', () {
    /// Every file under [dir], relative to it, sorted.
    List<String> filesUnder(String dir) =>
        Directory(dir)
            .listSync(recursive: true)
            .whereType<File>()
            .map((file) => file.path.substring(dir.length + 1))
            .toList()
          ..sort();

    test('emit --axes capability writes only the capability axis', () async {
      final (code, out, err) = await runCaptured([
        'emit',
        '--axes',
        'capability',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(code, ExitProtocol.success, reason: err);
      final written = filesUnder(zuraffaDir.path);
      expect(written, isNotEmpty);
      expect(
        written.where(
          (path) =>
              path.startsWith('lib/src/') &&
              !path.startsWith('lib/src/data/providers/') &&
              // `lib/src/version.dart` is a SHARED derived file, not an axis
              // member: #362 moved it into the emitter so `verify --strict` can
              // pin it, and it is written with the barrel, the pubspec and the
              // smoke test on every run (it is the full-emission golden's
              // fourth shared derived file). Flagging it here would demand the
              // capability axis emit a file that belongs to none.
              path != 'lib/src/version.dart',
        ),
        isEmpty,
        reason: 'an unselected axis wrote a file: $written',
      );
      expect(
        written,
        contains('lib/src/data/providers/system_clock_provider.dart'),
      );
      expect(
        written,
        isNot(contains('lib/src/persistence/in_memory_store_datasource.dart')),
      );
      // The report names the selection instead of claiming the full facade.
      expect(out, contains('axes: capability'));
    });

    test(
      'emit without --axes writes the full facade, equal in two destinations',
      () async {
        final secondZuraffa = Directory('${root.path}/second/zuraffa');
        final secondFlutter = Directory('${root.path}/second/zuraffa_flutter');

        expect(
          await run([
            'emit',
            '--zuraffa',
            zuraffaDir.path,
            '--zuraffa-flutter',
            flutterDir.path,
          ]),
          ExitProtocol.success,
        );
        final (secondCode, secondOut, secondErr) = await runCaptured([
          'emit',
          '--zuraffa',
          secondZuraffa.path,
          '--zuraffa-flutter',
          secondFlutter.path,
        ]);

        expect(secondCode, ExitProtocol.success, reason: secondErr);
        expect(secondOut, isNot(contains('axes:')));
        expect(
          filesUnder(zuraffaDir.path),
          filesUnder(secondZuraffa.path),
          reason: 'the file set must not depend on the destination',
        );
        for (final path in filesUnder(zuraffaDir.path)) {
          expect(
            File('${secondZuraffa.path}/$path').readAsBytesSync(),
            File('${zuraffaDir.path}/$path').readAsBytesSync(),
            reason: '$path differs between destinations',
          );
        }
      },
    );

    test('verify --axes exits 0 on a matching subset and 3 on an edited one', () async {
      await run([
        'emit',
        '--axes',
        'capability',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(
        await run([
          'verify',
          '--strict',
          '--axes',
          'capability',
          '--zuraffa',
          zuraffaDir.path,
          '--zuraffa-flutter',
          flutterDir.path,
        ]),
        ExitProtocol.success,
      );

      File(
        '${zuraffaDir.path}/lib/src/data/providers/system_clock_provider.dart',
      ).writeAsStringSync('// manual edit\n');

      expect(
        await run([
          'verify',
          '--strict',
          '--axes',
          'capability',
          '--zuraffa',
          zuraffaDir.path,
          '--zuraffa-flutter',
          flutterDir.path,
        ]),
        ExitProtocol.drift,
      );
    });

    test(
      'an unknown axis is a usage error with the standard fix line',
      () async {
        final err = StringBuffer();
        final runner = CliRunner()
          ..add(selfHostCommand(coreBarrelPath: barrel));
        final code = await runner.run(
          ['self-host', 'emit', '--axes', 'capability,frobnicate'],
          out: StringBuffer(),
          err: err,
        );

        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('unknown axis frobnicate'));
        expect(
          err.toString(),
          contains(ExitProtocol.fixLine('run `zfa self-host --help`')),
        );
      },
    );

    test(
      'an empty --axes is a usage error, not a silent full emission',
      () async {
        final err = StringBuffer();
        final runner = CliRunner()
          ..add(selfHostCommand(coreBarrelPath: barrel));
        final code = await runner.run(
          ['self-host', 'emit', '--axes=', '--zuraffa', zuraffaDir.path],
          out: StringBuffer(),
          err: err,
        );

        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('empty axis name'));
        expect(
          File('${zuraffaDir.path}/lib/zuraffa.dart'),
          isNot(isFile),
          reason: 'a refused selection must write nothing',
        );
      },
    );

    test('--axes takes a value and the inline form', () async {
      final err = StringBuffer();
      final runner = CliRunner()..add(selfHostCommand(coreBarrelPath: barrel));

      expect(
        await runner.run(
          ['self-host', 'emit', '--axes'],
          out: StringBuffer(),
          err: err,
        ),
        ExitProtocol.usage,
      );
      expect(err.toString(), contains('Missing argument for "--axes"'));

      expect(
        await run([
          'emit',
          '--axes=link,testing',
          '--zuraffa',
          zuraffaDir.path,
          '--zuraffa-flutter',
          flutterDir.path,
        ]),
        ExitProtocol.success,
      );
      final written = filesUnder(zuraffaDir.path);
      expect(written, contains('lib/src/link/in_process_zfa_link.dart'));
      expect(written, contains('lib/zuraffa_testing.dart'));
      expect(
        written,
        isNot(contains('lib/src/data/providers/system_clock_provider.dart')),
      );
    });

    test('verify --help names every axis of the vocabulary', () async {
      final (_, out, _) = await runCaptured(['verify', '--help']);

      expect(out, contains('--axes'));
      // The help text hand-writes the axis list, so it is pinned to the
      // vocabulary here. It had already drifted once — `route` was missing
      // while the enum carried six — and a list that silently omits an axis
      // sends a consumer looking for a name the CLI then refuses.
      for (final axis in SelfHostAxis.ordered) {
        expect(
          out,
          contains(axis.wireName),
          reason: '${axis.name} is an axis the --axes help does not name',
        );
      }
      // Derived from the vocabulary rather than written out, so the count
      // cannot fall behind the list above.
      expect(
        out,
        contains('absent = all ${_spoken(SelfHostAxis.ordered.length)}'),
      );
    });
  });

  test(
    'resolves the core barrel from a relative rootUri against the config dir',
    () async {
      // A path dep's rootUri is written relative to the package_config.json in
      // .dart_tool (e.g. ../../zuraffa_core), not the process CWD. From the
      // package root the old CWD-relative join landed two levels too high.
      final coreRoot = Directory('${root.path}/vendor/zuraffa_core');
      await coreRoot.create(recursive: true);
      File('${coreRoot.path}/lib/zuraffa_core.dart')
          .createSync(recursive: true);
      File('${coreRoot.path}/lib/zuraffa_core.dart')
          .writeAsStringSync("export 'src/core.dart' show Result;\n");
      File('${coreRoot.path}/lib/src/core.dart').createSync(recursive: true);
      File('${coreRoot.path}/lib/src/core.dart')
          .writeAsStringSync('class Result {}\n');

      final toolDir = Directory('${root.path}/.dart_tool');
      await toolDir.create(recursive: true);
      File('${toolDir.path}/package_config.json').writeAsStringSync(
        '{"configVersion":2,"packages":['
        '{"name":"zuraffa_core","rootUri":"../vendor/zuraffa_core",'
        '"packageUri":"lib/","languageVersion":"3.0"}]}',
      );

      // No coreBarrelPath override — the command must resolve it from cwd.
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await selfHostCommand().run([
        'emit',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(File('${zuraffaDir.path}/lib/zuraffa.dart'), isFile);
    },
  );

  test(
    'resolves the core barrel from a percent-encoded relative rootUri',
    () async {
      // issue #2222: the inline _resolveRootUri joined a relative rootUri raw,
      // so %20 (a space in the vendor path) was not found and the barrel
      // resolved to a non-existent path. The shared reader percent-decodes.
      final coreRoot = Directory('${root.path}/vendor/my core/zuraffa_core');
      await coreRoot.create(recursive: true);
      File('${coreRoot.path}/lib/zuraffa_core.dart')
          .createSync(recursive: true);
      File('${coreRoot.path}/lib/zuraffa_core.dart')
          .writeAsStringSync("export 'src/core.dart' show Result;\n");
      File('${coreRoot.path}/lib/src/core.dart').createSync(recursive: true);
      File('${coreRoot.path}/lib/src/core.dart')
          .writeAsStringSync('class Result {}\n');

      final toolDir = Directory('${root.path}/.dart_tool');
      await toolDir.create(recursive: true);
      File('${toolDir.path}/package_config.json').writeAsStringSync(
        '{"configVersion":2,"packages":['
        '{"name":"zuraffa_core","rootUri":"../vendor/my%20core/zuraffa_core",'
        '"packageUri":"lib/","languageVersion":"3.0"}]}',
      );

      // No coreBarrelPath override — the command must resolve it from cwd.
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await selfHostCommand().run([
        'emit',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(File('${zuraffaDir.path}/lib/zuraffa.dart'), isFile);
    },
  );

  group('relative path options resolve against the run context', () {
    // The full facade's emit hits a PRE-EXISTING, unrelated dart_format bug
    // in the durable-storage (di/persistence) emitter — reproducible on clean
    // master, out of #2217 scope, not fixed here. These tests use a narrow
    // axis subset that avoids it so the path resolution itself is testable.
    const axes = '--axes capability,link,testing,sync';

    test(
      'relative --zuraffa/--zuraffa-flutter resolve against the run context',
      () async {
        final code = await run([
          'emit',
          ...axes.split(' '),
          '--zuraffa',
          'out/zuraffa',
          '--zuraffa-flutter',
          'out/zuraffa_flutter',
        ]);

        expect(code, ExitProtocol.success);
        expect(File('${root.path}/out/zuraffa/pubspec.yaml'), isFile);
        expect(File('${root.path}/out/zuraffa_flutter/pubspec.yaml'), isFile);
      },
    );

    test('a relative --core-barrel resolves against the run context', () async {
      // A vendor zuraffa_core barrel under the run context, passed relative
      // as --core-barrel; the command must resolve it against -C, not the
      // process cwd, before emitting (narrow axes avoid the pre-existing
      // emitter bug noted on this group).
      File('${root.path}/vendor/zuraffa_core/lib/zuraffa_core.dart')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          "export 'src/core.dart' show Result, ZfaContext;\n",
        );
      File('${root.path}/vendor/zuraffa_core/lib/src/core.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('class Result {}\nclass ZfaContext {}\n');

      final out = StringBuffer();
      final err = StringBuffer();
      final code = await selfHostCommand().run([
        'emit',
        '--axes',
        'capability,link,testing,sync',
        '--core-barrel',
        'vendor/zuraffa_core/lib/zuraffa_core.dart',
        '--zuraffa',
        'out2/zuraffa',
        '--zuraffa-flutter',
        'out2/zuraffa_flutter',
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

      expect(code, ExitProtocol.success, reason: err.toString());
      expect(File('${root.path}/out2/zuraffa/pubspec.yaml'), isFile);
    });
  });

  group('--all (lockstep)', () {
    test('emits both packages and verifies them together', () async {
      final (code, out, err) = await runCaptured([
        '--all',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ]);

      expect(code, ExitProtocol.success, reason: err);
      expect(File('${zuraffaDir.path}/pubspec.yaml'), isFile);
      expect(File('${flutterDir.path}/pubspec.yaml'), isFile);
      expect(out, contains('lockstep'));
    });

    test('--help documents --all', () async {
      final out = StringBuffer();
      final code = await selfHostCommand(coreBarrelPath: barrel).run([
        '--all',
        '--help',
      ], CliRunContext(stdout: out, stderr: StringBuffer(), cwd: root.path));

      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('--all'));
    });

    test('a missing core barrel is usage (2)', () async {
      final out = StringBuffer();
      final err = StringBuffer();
      final code = await selfHostCommand().run([
        '--all',
        '--zuraffa',
        zuraffaDir.path,
        '--zuraffa-flutter',
        flutterDir.path,
      ], CliRunContext(stdout: out, stderr: err, cwd: root.path));

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('zuraffa_core'));
    });
  });
}

/// The `--axes` help spells its default-selection count as a word ("all
/// seven"). Spelling the expectation from the vocabulary keeps it derived:
/// the test cannot pass against a count that names fewer axes than exist.
String _spoken(int count) => const <int, String>{
  1: 'one',
  2: 'two',
  3: 'three',
  4: 'four',
  5: 'five',
  6: 'six',
  7: 'seven',
  8: 'eight',
  9: 'nine',
  10: 'ten',
}[count]!;
