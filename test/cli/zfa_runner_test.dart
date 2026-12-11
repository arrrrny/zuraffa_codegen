import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/zfa_command.dart';
import 'package:zuraffa_codegen/src/cli/zfa_runner.dart';

/// The `args` kernel behind [CliRunner]: one command tree, one grammar.
///
/// [ZfaCommandRunner] owns the top-level flags (`--version`, `--help`), the
/// help command `args` provides, and the `Command`/`ArgParser` translation of
/// the declarative [CliCommand] model.
void main() {
  CliCommand leaf(
    String name, {
    void Function(ArgParser parser)? configure,
    bool acceptsPositionals = false,
    Future<int> Function(ArgResults results, CliRunContext context)? execute,
  }) => CliCommand(
    name: name,
    usage: 'the $name operation',
    configure: configure,
    acceptsPositionals: acceptsPositionals,
    execute: execute ?? (_, _) async => ExitProtocol.success,
  );

  test(
    'dispatches to a nested child with parsed flags and positionals',
    () async {
      final runner = ZfaCommandRunner(out: StringBuffer(), err: StringBuffer());
      ArgResults? seen;
      runner.addZfaCommand(
        CliCommand(
          name: 'group',
          usage: 'a command group',
          children: [
            leaf(
              'child',
              acceptsPositionals: true,
              configure: (parser) => parser
                ..addFlag('json', negatable: false)
                ..addOption('spec'),
              execute: (results, _) async {
                seen = results;
                return ExitProtocol.success;
              },
            ),
          ],
          execute: (_, _) async => ExitProtocol.success,
        ),
      );

      final code = await runner.run([
        'group',
        'child',
        'Product',
        '--json',
        '--spec',
        '{"a":1}',
      ]);

      expect(code, ExitProtocol.success);
      expect(seen!.rest, ['Product']);
      expect(seen!['json'], isTrue);
      expect(seen!['spec'], '{"a":1}');
    },
  );

  test(
    'a flag parsed on the parent reaches the child that declares it',
    () async {
      final runner = ZfaCommandRunner(out: StringBuffer(), err: StringBuffer());
      ArgResults? seen;
      runner.addZfaCommand(
        CliCommand(
          name: 'group',
          usage: 'a command group',
          configure: (parser) => parser.addFlag('json', negatable: false),
          children: [
            leaf(
              'child',
              configure: (parser) => parser.addFlag('json', negatable: false),
              execute: (results, _) async {
                seen = results;
                return ExitProtocol.success;
              },
            ),
          ],
          execute: (_, _) async => ExitProtocol.success,
        ),
      );

      // `args` hands the child its own ArgResults; the parent's --json must
      // still be visible, or `group --json child` silently drops it.
      final code = await runner.run(['group', '--json', 'child']);

      expect(code, ExitProtocol.success);
      expect(seen!['json'], isTrue);
    },
  );

  test(
    'an unknown subcommand is a usage exception naming its parent',
    () async {
      final runner = ZfaCommandRunner(out: StringBuffer(), err: StringBuffer());
      runner.addZfaCommand(
        CliCommand(
          name: 'entity',
          usage: 'entity subcommands',
          children: [leaf('migrate')],
          execute: (_, _) async => ExitProtocol.success,
        ),
      );

      await expectLater(
        runner.run(['entity', 'destroy']),
        throwsA(
          isA<UsageException>().having(
            (error) => error.message,
            'message',
            contains(
              'Could not find a subcommand named "destroy" for "zfa entity"',
            ),
          ),
        ),
      );
    },
  );

  test(
    'a CliUsageException renders the message and the group fix line',
    () async {
      final err = StringBuffer();
      final runner = ZfaCommandRunner(out: StringBuffer(), err: err);
      runner.addZfaCommand(
        CliCommand(
          name: 'self-host',
          usage: 'emit or verify the Layer 3 packages',
          children: [
            leaf(
              'verify',
              execute: (_, _) async => throw CliUsageException('bad axes'),
            ),
          ],
          execute: (_, _) async => ExitProtocol.success,
        ),
      );

      final code = await runner.run(['self-host', 'verify']);

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('bad axes'));
      expect(err.toString(), contains('run `zfa self-host --help`'));
    },
  );

  test('--version answers before dispatch when the flag is enabled', () async {
    final out = StringBuffer();
    final runner = ZfaCommandRunner(
      out: out,
      err: StringBuffer(),
      handleVersionFlag: true,
    );

    final code = await runner.run(['--version']);

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('zuraffa_codegen'));
  });

  test('a bare invocation prints usage and exits successfully', () async {
    final out = StringBuffer();
    final runner = ZfaCommandRunner(out: out, err: StringBuffer())
      ..addZfaCommand(leaf('make'));

    final code = await runner.run(const []);

    expect(code, ExitProtocol.success);
    expect(out.toString(), contains('make'));
    expect(out.toString(), contains('Exit codes:'));
  });

  test('--help prints the usage and the exit-code table', () async {
    final out = StringBuffer();
    final runner = ZfaCommandRunner(out: out, err: StringBuffer())
      ..addZfaCommand(leaf('make'));

    final code = await runner.run(['--help']);

    expect(code, isNull);
    expect(out.toString(), contains('make'));
    expect(out.toString(), contains('Exit codes:'));
  });

  test('the built-in help command lists registered commands', () async {
    final out = StringBuffer();
    final runner = ZfaCommandRunner(out: out, err: StringBuffer())
      ..addZfaCommand(leaf('make'));

    final code = await runner.run(['help']);

    expect(code, isNull);
    expect(out.toString(), contains('make'));
  });
}
