import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

/// A staleness probe that never has anything to say — keeps the CLI tests
/// off the real install marker and git.
BinaryStaleness quietStaleness({String? warning}) => _QuietStaleness(warning);

class _QuietStaleness extends BinaryStaleness {
  _QuietStaleness(this._warning);
  final String? _warning;

  @override
  Future<String?> warningFor({String? cwd}) async => _warning;
}

void main() {
  group('CliInvocation.parse', () {
    test('defaults to help on empty argv', () {
      final invocation = CliInvocation.parse(const []);
      expect(invocation.command, 'help');
      expect(invocation.args, isEmpty);
    });

    test('splits the first token off as the command', () {
      final invocation = CliInvocation.parse(const [
        'make',
        'Product',
        '--plan',
      ]);
      expect(invocation.command, 'make');
      expect(invocation.args, ['Product', '--plan']);
    });
  });

  group('CliRunner', () {
    test('runs the selected command and returns its exit code', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async {
              context.stdout.writeln('made ${args.first}');
              return ExitProtocol.success;
            },
          ),
        );
      final out = StringBuffer();
      final err = StringBuffer();

      final code = await runner.run(['make', 'Product'], out: out, err: err);

      expect(code, ExitProtocol.success);
      expect(out.toString().trim(), 'made Product');
      expect(err.toString(), isEmpty);
    });

    test('an unknown command is a usage error with a fix line', () async {
      final runner = CliRunner(staleness: quietStaleness());
      final err = StringBuffer();

      final code = await runner.run(['nope'], out: StringBuffer(), err: err);

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('unknown command "nope"'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('help lists every command and the exit table', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async => ExitProtocol.success,
          ),
        );
      final out = StringBuffer();

      expect(
        await runner.run(const ['help'], out: out, err: StringBuffer()),
        ExitProtocol.success,
      );
      expect(out.toString(), contains('make'));
      expect(out.toString(), contains('Exit codes:'));
      expect(out.toString(), contains(ExitProtocol.tableDoc));
    });

    test('a CliUsageException from a body maps onto the usage code', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async =>
                throw CliUsageException('missing entity name'),
          ),
        );
      final err = StringBuffer();

      final code = await runner.run(['make'], out: StringBuffer(), err: err);

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('missing entity name'));
      expect(err.toString(), contains('zfa make --help'));
    });

    test(
      'an unexpected error is a failure and prints its stack trace',
      () async {
        final runner = CliRunner(staleness: quietStaleness())
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              run: (args, context) async => throw StateError('boom'),
            ),
          );
        final err = StringBuffer();

        final code = await runner.run(['make'], out: StringBuffer(), err: err);

        expect(code, ExitProtocol.failure);
        expect(err.toString(), contains('boom'));
        expect(err.toString(), contains('--> fix:'));
      },
    );

    test(
      'a body returning a legacy 64 exits as the canonical usage code',
      () async {
        final runner = CliRunner(staleness: quietStaleness())
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              run: (args, context) async => ExitProtocol.legacyUsage,
            ),
          );

        expect(
          await runner.run(['make'], out: StringBuffer(), err: StringBuffer()),
          ExitProtocol.usage,
        );
      },
    );

    test(
      '-C <dir> reaches the context and is stripped from the args',
      () async {
        String? seenCwd;
        List<String> seenArgs = const [];
        final runner = CliRunner(staleness: quietStaleness())
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              run: (args, context) async {
                seenArgs = args;
                seenCwd = context.cwd;
                return ExitProtocol.success;
              },
            ),
          );

        await runner.run(
          const ['make', '-C', '/tmp/project', 'Product'],
          out: StringBuffer(),
          err: StringBuffer(),
        );

        expect(seenCwd, '/tmp/project');
        expect(seenArgs, ['Product']);
      },
    );

    test('-C<dir> without a space is also honoured', () async {
      String? seenCwd;
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async {
              seenCwd = context.cwd;
              return ExitProtocol.success;
            },
          ),
        );

      await runner.run(
        const ['make', '-C/tmp/other'],
        out: StringBuffer(),
        err: StringBuffer(),
      );

      expect(seenCwd, '/tmp/other');
    });

    test('a trailing -C with no value is a usage error', () async {
      List<String>? seenArgs;
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async {
              seenArgs = args;
              return ExitProtocol.success;
            },
          ),
        );
      final err = StringBuffer();

      final code = await runner.run(
        const ['make', 'Product', '-C'],
        out: StringBuffer(),
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(seenArgs, isNull, reason: 'the command never ran');
      expect(err.toString(), contains('-C'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('the staleness warning is printed once before dispatch', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness(warning: 'stale!'))
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            run: (args, context) async => ExitProtocol.success,
          ),
        );

      await runner.run(['make'], out: StringBuffer(), err: err);

      expect(err.toString().trim(), 'stale!');
    });

    test('a command may not be registered twice', () {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'a',
            run: (args, context) async => ExitProtocol.success,
          ),
        );

      expect(
        () => runner.add(
          CliCommand(
            name: 'make',
            usage: 'b',
            run: (args, context) async => ExitProtocol.success,
          ),
        ),
        throwsArgumentError,
      );
    });

    test('commandNames is sorted for help output', () {
      final runner = CliRunner(staleness: quietStaleness())
        ..addAll([
          CliCommand(
            name: 'doctor',
            usage: 'a',
            run: (args, context) async => ExitProtocol.success,
          ),
          CliCommand(
            name: 'build',
            usage: 'b',
            run: (args, context) async => ExitProtocol.success,
          ),
        ]);

      expect(runner.commandNames, ['build', 'doctor']);
    });

    test('defaultCwd is the process working directory', () {
      expect(CliRunner.defaultCwd(), Directory.current.path);
    });
  });
}
