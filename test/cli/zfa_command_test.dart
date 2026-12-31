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
      acceptsPositionals: true,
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
      expect(out.toString(), startsWith('generate a feature'));
      expect(out.toString(), contains('--help'));
    });
  }

  test('an undeclared flag is a usage exception, not silently ignored', () {
    final command = CliCommand(
      name: 'make',
      usage: 'generate a feature',
      execute: (_, _) async => ExitProtocol.success,
    );

    expect(
      () => command.run(['--bogus'], context()),
      throwsA(
        isA<CliUsageException>().having(
          (error) => error.message,
          'message',
          contains('Could not find an option named "--bogus"'),
        ),
      ),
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

  test('run dispatches a leading child, which owns its own flags', () async {
    final out = StringBuffer();
    final parent = CliCommand(
      name: 'entity',
      usage: 'entity subcommands',
      execute: (_, _) async => ExitProtocol.success,
      children: [
        CliCommand(
          name: 'migrate',
          usage: 'migrate an entity',
          configure: (parser) => parser.addOption('from'),
          execute: (results, _) async {
            out.writeln('migrate from ${results['from']}');
            return ExitProtocol.success;
          },
        ),
      ],
    );

    final code = await parent.run(['migrate', '--from', '2'], context());

    expect(code, ExitProtocol.success);
    expect(out.toString().trim(), 'migrate from 2');
  });

  test('run parses its own flags before dispatching a child', () async {
    final out = StringBuffer();
    final parent = CliCommand(
      name: 'proof',
      usage: 'proof operations',
      configure: (parser) => parser.addFlag('json', negatable: false),
      execute: (_, _) async => ExitProtocol.success,
      children: [
        CliCommand(
          name: 'check',
          usage: 'check the tree',
          configure: (parser) => parser.addFlag('json', negatable: false),
          execute: (results, _) async {
            out.writeln('checked json=${results['json']}');
            return ExitProtocol.success;
          },
        ),
      ],
    );

    final code = await parent.run(['--json', 'check'], context());

    expect(code, ExitProtocol.success);
    // The flag is parsed on the parent and re-asserted for the child that
    // declares it too: `proof --json check` and `proof check --json` agree.
    expect(out.toString().trim(), 'checked json=true');
  });

  test('a parent-only flag never reaches a child that lacks it', () async {
    final parent = CliCommand(
      name: 'group',
      usage: 'a command group',
      configure: (parser) => parser.addFlag('json', negatable: false),
      execute: (_, _) async => ExitProtocol.success,
      children: [
        CliCommand(
          name: 'child',
          usage: 'the child operation',
          execute: (_, _) async => ExitProtocol.success,
        ),
      ],
    );

    // The child does not declare --json, so re-asserting it would turn a
    // valid invocation into a usage error.
    expect(
      await parent.run(['--json', 'child'], context()),
      ExitProtocol.success,
    );
  });

  test('an unknown subcommand is a usage error with a fix line', () async {
    final err = StringBuffer();
    final parent = CliCommand(
      name: 'entity',
      usage: 'entity subcommands',
      execute: (_, _) async => ExitProtocol.success,
      children: [
        CliCommand(
          name: 'migrate',
          usage: 'migrate an entity',
          execute: (_, _) async => ExitProtocol.success,
        ),
      ],
    );

    final code = await parent.run(['destroy'], context(err: err));

    expect(code, ExitProtocol.usage);
    expect(
      err.toString(),
      contains('Could not find a subcommand named "destroy"'),
    );
    expect(err.toString(), contains('--> fix:'));
  });

  // #2181: `args.indexOf(results.rest.first)` matched an earlier parent option
  // VALUE equal to the subcommand name (`proof --target verify verify`), sliced
  // from there and re-passed the subcommand to the child as a positional. The
  // walk must skip option values and find the real subcommand token.
  group('subcommand index past an option value (issue 2181)', () {
    CliRunContext context({StringBuffer? out}) =>
        CliRunContext(stdout: out ?? StringBuffer(), stderr: StringBuffer());

    test('an earlier option value equal to the subcommand does not steal the '
        'index', () async {
      final out = StringBuffer();
      final parent = CliCommand(
        name: 'proof',
        usage: 'proof operations',
        configure: (parser) => parser.addOption('target'),
        execute: (_, _) async => ExitProtocol.success,
        children: [
          CliCommand(
            name: 'verify',
            usage: 'verify a tree',
            acceptsPositionals: true,
            execute: (results, _) async {
              out.writeln('rest=${results.rest.join(',')}');
              return ExitProtocol.success;
            },
          ),
        ],
      );

      // '--target verify' consumes the first 'verify' as its value; the second
      // 'verify' is the subcommand, and 'deep' is its own argument.
      final code = await parent.run([
        '--target',
        'verify',
        'verify',
        'deep',
      ], context(out: out));

      expect(code, ExitProtocol.success);
      // The subcommand token must not be re-passed to the child as a positional.
      expect(out.toString().trim(), 'rest=deep');
    });

    test(
      'an option value that differs from the subcommand is unaffected',
      () async {
        final out = StringBuffer();
        final parent = CliCommand(
          name: 'proof',
          usage: 'proof operations',
          configure: (parser) => parser.addOption('target'),
          execute: (_, _) async => ExitProtocol.success,
          children: [
            CliCommand(
              name: 'verify',
              usage: 'verify a tree',
              acceptsPositionals: true,
              execute: (results, _) async {
                out.writeln('rest=${results.rest.join(',')}');
                return ExitProtocol.success;
              },
            ),
          ],
        );

        final code = await parent.run([
          '--target',
          'other',
          'verify',
          'deep',
        ], context(out: out));

        expect(code, ExitProtocol.success);
        expect(out.toString().trim(), 'rest=deep');
      },
    );
  });
}
