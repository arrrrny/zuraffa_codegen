import 'package:args/args.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/zfa_command.dart';

/// The declarative command node every `zfa` subcommand is built from.
///
/// [CliCommand.run] is the direct-invocation seam: it parses the node's own
/// flags, answers `--help` exactly like the runner, and hands the body parsed
/// [ArgResults] so no command re-invents flag parsing.
void main() {
  CliRunContext context({StringBuffer? out, StringBuffer? err}) =>
      CliRunContext(
        stdout: out ?? StringBuffer(),
        stderr: err ?? StringBuffer(),
      );

  test('run parses declared flags and positionals for the body', () async {
    ArgResults? seen;
    final command = CliCommand(
      name: 'make',
      usage: 'generate a feature',
      configure: (parser) => parser
        ..addFlag('json', negatable: false)
        ..addOption('spec'),
      execute: (results, _) async {
        seen = results;
        return ExitProtocol.success;
      },
    );

    final code = await command.run([
      'Product',
      '--json',
      '--spec',
      '{"a":1}',
    ], context());

    expect(code, ExitProtocol.success);
    expect(seen!.rest, ['Product']);
    expect(seen!['json'], isTrue);
    expect(seen!['spec'], '{"a":1}');
  });

  for (final flag in ['--help', '-h']) {
    test('$flag prints the usage and never runs the body', () async {
      var ran = false;
      final out = StringBuffer();
      final command = CliCommand(
        name: 'make',
        usage: 'generate a feature',
        execute: (_, _) async {
          ran = true;
          return ExitProtocol.success;
        },
      );

      final code = await command.run([flag], context(out: out));

      expect(code, ExitProtocol.success);
      expect(ran, isFalse);
      expect(out.toString().trim(), 'generate a feature');
    });
  }

  test('an undeclared flag is a parse error, not silently ignored', () {
    final command = CliCommand(
      name: 'make',
      usage: 'generate a feature',
      execute: (_, _) async => ExitProtocol.success,
    );

    expect(
      () => command.run(['--bogus'], context()),
      throwsA(isA<ArgParserException>()),
    );
  });

  test('a CliUsageException from the body reaches the caller', () {
    final command = CliCommand(
      name: 'make',
      usage: 'generate a feature',
      execute: (_, _) async => throw CliUsageException('missing entity name'),
    );

    expect(
      () => command.run(const [], context()),
      throwsA(
        isA<CliUsageException>().having(
          (error) => error.message,
          'message',
          'missing entity name',
        ),
      ),
    );
  });

  test('children are exposed read-only', () {
    final child = CliCommand(
      name: 'migrate',
      usage: 'migrate an entity',
      execute: (_, _) async => ExitProtocol.success,
    );
    final parent = CliCommand(
      name: 'entity',
      usage: 'entity subcommands',
      children: [child],
      execute: (_, _) async => ExitProtocol.success,
    );

    expect(parent.children, [child]);
    expect(() => parent.children.add(child), throwsUnsupportedError);
  });
}
