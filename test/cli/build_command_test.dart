import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/build_command.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

/// One spawn recorded by [_FakeProcessManager].
class _Spawn {
  _Spawn(this.executable, this.arguments, this.workingDirectory);

  final String executable;
  final List<String> arguments;
  final String? workingDirectory;
}

/// A fake process manager: records spawns, answers a fixed result, and never
/// touches the real toolchain — the seam [lib/src/cli/process_manager.dart]
/// exists for.
class _FakeProcessManager implements ZfaProcessManager {
  _FakeProcessManager({required this.result});

  final ZfaProcessResult result;
  final List<_Spawn> spawns = [];

  @override
  Future<ZfaProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Duration? timeout,
  }) async {
    spawns.add(_Spawn(executable, arguments, workingDirectory));
    return result;
  }

  @override
  ZfaProcessResult runSync(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) => throw UnimplementedError('zfa build must not block on a child');

  @override
  Future<ZfaProcess> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
  }) => throw UnimplementedError('zfa build must not stream a child');

  @override
  bool canRun(String executable) => false;
}

CliRunContext _context({String? cwd, StringBuffer? out, StringBuffer? err}) =>
    CliRunContext(
      stdout: out ?? StringBuffer(),
      stderr: err ?? StringBuffer(),
      cwd: cwd,
    );

/// A throwaway consumer carrying a colocated zorphy entity, the shape the
/// fleet's `scripts/consumer_fixtures` build: a `zorphy` dev dependency (the
/// `zorphy:zorphy` build_runner builder), `build_runner`, and a build.yaml
/// that enables it with the combining builder off.
String _consumerPubspec() => '''
name: zfa_build_consumer
environment:
  sdk: ^3.14.0
dependencies:
  zorphy_annotation: ^3.11.8
dev_dependencies:
  zorphy: ^3.11.8
  build_runner: ^2.16.1
''';

String _consumerBuildYaml() => '''
targets:
  \$default:
    builders:
      zorphy:zorphy:
        enabled: true
      source_gen|combining_builder:
        enabled: false
''';

String _entitySource({bool withPrice = false}) =>
    '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'product.zorphy.dart';

@ZorphyEntity(principalKey: #id)
class \$Product {
  const \$Product({required this.id, required this.name${withPrice ? ', required this.price' : ''}});

  final String id;
  final String name;${withPrice ? '\n  final int price;' : ''}
}
''';

Directory _newConsumer() {
  final dir = Directory.systemTemp.createTempSync('zfa_build_consumer_');
  File(p.join(dir.path, 'pubspec.yaml')).writeAsStringSync(_consumerPubspec());
  File(p.join(dir.path, 'build.yaml')).writeAsStringSync(_consumerBuildYaml());
  Directory(p.join(dir.path, 'lib', 'src')).createSync(recursive: true);
  File(p.join(dir.path, 'lib', 'src', 'product.dart'))
      .writeAsStringSync(_entitySource());
  return dir;
}

/// Resolves the consumer's dependencies from the local pub cache; the zorphy
/// and build_runner versions the repo pins are already there (spike-verified).
Future<void> _resolveConsumer(Directory consumer) async {
  final result = await Process.run('dart', [
    'pub',
    'get',
    '--offline',
  ], workingDirectory: consumer.path).timeout(const Duration(minutes: 2));
  if (result.exitCode != 0) {
    fail(
      'dart pub get --offline failed in ${consumer.path}:\n'
      '${result.stdout}\n${result.stderr}',
    );
  }
}

void main() {
  group('zfa build', () {
    test('--help prints the usage and never spawns a process', () async {
      final out = StringBuffer();
      final manager = _FakeProcessManager(
        result: const ZfaProcessResult(exitCode: 0),
      );
      final code = await buildCommand(processManager: manager)
          .run(['--help'], _context(out: out));
      expect(code, ExitProtocol.success);
      expect(out.toString(), contains('build'));
      expect(manager.spawns, isEmpty);
    });

    test(
      'a directory without pubspec.yaml is a usage error and spawns nothing',
      () async {
        final tmp = Directory.systemTemp.createTempSync('zfa_build_nopubspec_');
        addTearDown(() => tmp.deleteSync(recursive: true));
        final err = StringBuffer();
        final manager = _FakeProcessManager(
          result: const ZfaProcessResult(exitCode: 0),
        );
        final code = await buildCommand(processManager: manager)
            .run(const [], _context(cwd: tmp.path, err: err));
        expect(code, ExitProtocol.usage);
        expect(err.toString(), contains('no pubspec.yaml'));
        expect(manager.spawns, isEmpty);
      },
    );

    test('runs `dart run build_runner build` in the consumer root and passes '
        'when it exits 0', () async {
      final tmp = Directory.systemTemp.createTempSync('zfa_build_ok_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      File(p.join(tmp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: consumer\n');
      final out = StringBuffer();
      final manager = _FakeProcessManager(
        result: const ZfaProcessResult(exitCode: 0, stdout: 'built'),
      );
      final code = await buildCommand(processManager: manager)
          .run(const [], _context(cwd: tmp.path, out: out));
      expect(code, ExitProtocol.success);
      expect(manager.spawns, hasLength(1));
      expect(manager.spawns.single.arguments, ['run', 'build_runner', 'build']);
      expect(manager.spawns.single.workingDirectory, tmp.path);
      expect(p.basename(manager.spawns.single.executable), contains('dart'));
      expect(out.toString(), contains('build passed'));
    });

    test('honors the global -C directory as the consumer root', () async {
      final tmp = Directory.systemTemp.createTempSync('zfa_build_c_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      File(p.join(tmp.path, 'pubspec.yaml'))
          .writeAsStringSync('name: consumer\n');
      final manager = _FakeProcessManager(
        result: const ZfaProcessResult(exitCode: 0),
      );
      final outside = Directory.systemTemp.createTempSync('zfa_build_outside_');
      addTearDown(() => outside.deleteSync(recursive: true));
      // `-C` is extracted by the runner (cli_runner.dart), not the command
      // node, so drive the real runner: the command must see -C's directory
      // as its root.
      final runner = CliRunner()..add(buildCommand(processManager: manager));
      final code = await runner.run(
        ['-C', tmp.path, 'build'],
        out: StringBuffer(),
        err: StringBuffer(),
      );
      expect(code, ExitProtocol.success);
      expect(manager.spawns.single.workingDirectory, tmp.path);
    });

    test(
      'propagates a build_runner failure and prints its output, unmasked',
      () async {
        final tmp = Directory.systemTemp.createTempSync('zfa_build_fail_');
        addTearDown(() => tmp.deleteSync(recursive: true));
        File(p.join(tmp.path, 'pubspec.yaml'))
            .writeAsStringSync('name: consumer\n');
        final err = StringBuffer();
        final manager = _FakeProcessManager(
          result: const ZfaProcessResult(
            exitCode: 2,
            stdout: '',
            stderr: 'build_runner exploded on purpose',
          ),
        );
        final code = await buildCommand(processManager: manager)
            .run(const [], _context(cwd: tmp.path, err: err));
        expect(code, ExitProtocol.failure);
        expect(err.toString(), contains('build_runner exploded on purpose'));
      },
    );

    test(
      'e2e: regenerates the .zorphy.dart part, updates it after an input edit, '
      'and is clean when up to date',
      () async {
        final consumer = _newConsumer();
        addTearDown(() => consumer.deleteSync(recursive: true));
        await _resolveConsumer(consumer);

        final build = buildCommand(); // the real process manager
        final first = await build.run(const [], _context(cwd: consumer.path));
        expect(
          first,
          ExitProtocol.success,
          reason: 'the first build on a real consumer must exit 0',
        );
        final part = p.join(consumer.path, 'lib', 'src', 'product.zorphy.dart');
        expect(File(part).existsSync(), isTrue);
        expect(File(part).readAsStringSync(), contains('class Product'));

        // An input edit regenerates the part with the new field.
        File(p.join(consumer.path, 'lib', 'src', 'product.dart'))
            .writeAsStringSync(_entitySource(withPrice: true));
        final second = await build.run(const [], _context(cwd: consumer.path));
        expect(
          second,
          ExitProtocol.success,
          reason: 'a rebuild after an input edit must exit 0',
        );
        expect(
          File(part).readAsStringSync(),
          contains('this.price'),
          reason: 'the regenerated part must carry the new field',
        );

        // No input change: build_runner reports up to date and exits 0, and
        // the part bytes are unchanged.
        final before = File(part).readAsStringSync();
        final third = await build.run(const [], _context(cwd: consumer.path));
        expect(
          third,
          ExitProtocol.success,
          reason: 'an up-to-date build must exit 0',
        );
        expect(File(part).readAsStringSync(), before);
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  });
}
