import 'dart:convert';
import 'dart:io';

import 'package:stack_trace/stack_trace.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/cli/make_command.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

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
  group('CliRunner', () {
    test('runs the selected command and returns its exit code', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            acceptsPositionals: true,
            execute: (results, context) async {
              context.stdout.writeln('made ${results.rest.first}');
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
      expect(err.toString(), contains('Could not find a command named "nope"'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('help lists every command and the exit table', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async => ExitProtocol.success,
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
            execute: (results, context) async =>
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
              execute: (results, context) async => throw StateError('boom'),
            ),
          );
        final err = StringBuffer();

        final code = await runner.run(['make'], out: StringBuffer(), err: err);

        expect(code, ExitProtocol.failure);
        expect(err.toString(), contains('boom'));
        expect(err.toString(), contains('--> fix:'));
      },
    );

    test('an async failure prints a causal chain, not a root frame', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async {
              await Future<void>.delayed(Duration.zero);
              throw StateError('boom');
            },
          ),
        );

      final code = await Chain.capture(
        () => runner.run(['make'], out: StringBuffer(), err: err),
      );

      expect(code, ExitProtocol.failure);
      final output = err.toString();
      expect(output, contains('Bad state: boom'));
      expect(
        output,
        contains('asynchronous gap'),
        reason: 'the chain must link the cause to the site that awaited it',
      );
      expect(output, contains('cli_runner_test.dart'));
    });

    test(
      'the fix line is the last line of stderr on an unexpected error',
      () async {
        final err = StringBuffer();
        final runner = CliRunner(staleness: quietStaleness())
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              execute: (results, context) async {
                await Future<void>.delayed(Duration.zero);
                throw StateError('boom');
              },
            ),
          );

        await Chain.capture(
          () => runner.run(['make'], out: StringBuffer(), err: err),
        );

        expect(
          nonEmptyLines(err.toString()).last,
          startsWith('--> fix:'),
          reason: 'agents parse the fix line as the final line of a failure',
        );
      },
    );

    test('the fix line is the last line of stderr on a usage error', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness());

      await runner.run(['nope'], out: StringBuffer(), err: err);

      expect(nonEmptyLines(err.toString()).last, startsWith('--> fix:'));
    });

    test('a ZfaMisuseError renders only its own report', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async =>
                throw ZfaMisuseError('bad spec', fixHint: 'pass a JSON object'),
          ),
        );

      final code = await runner.run(['make'], out: StringBuffer(), err: err);

      expect(code, ExitProtocol.failure);
      expect(nonEmptyLines(err.toString()), [
        'ZfaMisuseError: bad spec',
        '--> fix: pass a JSON object',
      ]);
    });

    test('--verbose is a global flag, never a command argument', () async {
      List<String>? seenArgs;
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            acceptsPositionals: true,
            execute: (results, context) async {
              seenArgs = results.rest;
              return ExitProtocol.success;
            },
          ),
        );

      await runner.run(
        const ['make', '--verbose', 'Product'],
        out: StringBuffer(),
        err: StringBuffer(),
      );

      expect(seenArgs, ['Product']);
    });

    test('--verbose switches the fix hint from re-run to fix', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async => throw StateError('boom'),
          ),
        );

      await Chain.capture(
        () => runner.run(
          const ['make', '--verbose'],
          out: StringBuffer(),
          err: err,
        ),
      );

      expect(err.toString(), isNot(contains('re-run with --verbose')));
    });

    test(
      'a body returning a legacy 64 exits as the canonical usage code',
      () async {
        final runner = CliRunner(staleness: quietStaleness())
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              execute: (results, context) async => ExitProtocol.legacyUsage,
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
              acceptsPositionals: true,
              execute: (results, context) async {
                seenArgs = results.rest;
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
            execute: (results, context) async {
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
            execute: (results, context) async {
              seenArgs = results.rest;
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
      expect(err.toString(), contains('missing directory after -C'));
      expect(err.toString(), contains('pass a directory after -C'));
      expect(err.toString(), contains('--> fix:'));
    });

    test('a lone -C is the same usage error', () async {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async => ExitProtocol.success,
          ),
        );
      final err = StringBuffer();

      final code = await runner.run(
        const ['-C'],
        out: StringBuffer(),
        err: err,
      );

      expect(code, ExitProtocol.usage);
      expect(err.toString(), contains('missing directory after -C'));
    });

    test('the staleness warning is printed once before dispatch', () async {
      final err = StringBuffer();
      final runner = CliRunner(staleness: quietStaleness(warning: 'stale!'))
        ..add(
          CliCommand(
            name: 'make',
            usage: 'generate a feature',
            execute: (results, context) async => ExitProtocol.success,
          ),
        );

      await runner.run(['make'], out: StringBuffer(), err: err);

      expect(err.toString().trim(), 'stale!');
    });

    test(
      'issue #2294: --json suppresses the staleness warning on stderr',
      () async {
        final err = StringBuffer();
        final out = StringBuffer();
        final runner = CliRunner(staleness: quietStaleness(warning: 'stale!'))
          ..add(
            CliCommand(
              name: 'make',
              usage: 'generate a feature',
              acceptsPositionals: true,
              configure: (parser) => parser.addFlag('json'),
              execute: (results, context) async => ExitProtocol.success,
            ),
          );

        final code = await runner.run(['make', '--json'], out: out, err: err);

        expect(code, ExitProtocol.success);
        expect(err.toString(), isEmpty); // --json: zero bytes on stderr
      },
    );

    test('a command may not be registered twice', () {
      final runner = CliRunner(staleness: quietStaleness())
        ..add(
          CliCommand(
            name: 'make',
            usage: 'a',
            execute: (results, context) async => ExitProtocol.success,
          ),
        );

      expect(
        () => runner.add(
          CliCommand(
            name: 'make',
            usage: 'b',
            execute: (results, context) async => ExitProtocol.success,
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
            execute: (results, context) async => ExitProtocol.success,
          ),
          CliCommand(
            name: 'build',
            usage: 'b',
            execute: (results, context) async => ExitProtocol.success,
          ),
        ]);

      expect(runner.commandNames, ['build', 'doctor']);
    });

    test('defaultCwd is the process working directory', () {
      expect(CliRunner.defaultCwd(), Directory.current.path);
    });
  });

  group('CliRunner malformed make input', () {
    test('a make step referencing an undeclared type fails closed: '
        'Failure (exit 1) with a non-empty diagnostic, never a silent success '
        'or a masked usage error', () async {
      // Real boundary: the actual `zfa make` command and registry, driven
      // through the runner under test. A usecase for a type that exists in no
      // library, with capability closure denied, is malformed make input — the
      // planner cannot resolve its types and must fail closed.
      final runner = CliRunner()..add(makeCommand());
      final out = StringBuffer();
      final err = StringBuffer();

      final code = await runner.run(
        ['make', 'usecase:ZzNoSuchTargetEntity', '--only', '--dry-run'],
        out: out,
        err: err,
      );

      expect(
        code,
        ExitProtocol.failure,
        reason:
            'an unsatisfiable make step is a runtime Failure (exit 1), '
            'not a usage error (2) and never a success (0)',
      );
      final diagnostic = '$out$err';
      expect(
        diagnostic.trim(),
        isNotEmpty,
        reason: 'the Failure must carry a non-empty diagnostic',
      );
      expect(
        diagnostic,
        contains('--> fix:'),
        reason: 'every non-zero exit carries a remediation line',
      );
    });
  });

  group('CausalFailureFormatter', () {
    Chain chainOf(List<String> traces) => Chain(traces.map(Trace.parseVM));

    test('keeps this package frames and drops foreign machinery', () {
      final chain = chainOf([
        '#0      cause (package:zuraffa_codegen/src/cli/cli_runner.dart:10:3)\n'
            '#1      deep (package:consumer/src/thing.dart:20:5)\n'
            '#2      outer (package:zuraffa_codegen/src/cli/cli_runner.dart:30:7)',
      ]);

      final rendered = const CausalFailureFormatter().format(chain);

      expect(rendered, isNotNull);
      expect(rendered, contains('cause'));
      expect(rendered, contains('outer'));
      expect(
        rendered,
        isNot(contains('thing.dart')),
        reason: 'a consumer package frame must not dominate the report',
      );
    });

    test('a link made only of foreign frames keeps its innermost frame', () {
      final chain = chainOf([
        '#0      thrower (package:consumer/src/thing.dart:20:5)\n'
            '#1      helper (package:consumer/src/other.dart:9:1)',
      ]);

      final rendered = const CausalFailureFormatter().format(chain);

      expect(rendered, contains('thrower'));
      expect(rendered, isNot(contains('helper')));
    });

    test('caps each link by default and shows every own frame verbose', () {
      final frames = [
        for (var i = 0; i < 6; i++)
          '#$i      own$i (package:zuraffa_codegen/src/cli/cli_runner.dart:${i + 1}:1)',
      ];
      final chain = chainOf([frames.join('\n')]);
      const formatter = CausalFailureFormatter(maxFramesPerLink: 2);

      final terse = formatter.format(chain)!;
      expect(terse, contains('own0'));
      expect(terse, contains('own1'));
      expect(terse, isNot(contains('own2')));

      final verbose = formatter.format(chain, verbose: true)!;
      expect(verbose, contains('own5'));
    });

    test('separates links with the asynchronous gap marker', () {
      final chain = chainOf([
        '#0      cause (package:zuraffa_codegen/src/a.dart:1:1)',
        '#0      awaitSite (package:zuraffa_codegen/src/b.dart:2:2)',
      ]);

      final rendered = const CausalFailureFormatter().format(chain)!;

      expect(rendered, contains('asynchronous gap'));
      expect(
        rendered.indexOf('cause'),
        lessThan(rendered.indexOf('awaitSite')),
      );
    });

    test('returns null when no frame survives', () {
      expect(const CausalFailureFormatter().format(Chain(<Trace>[])), isNull);
    });
  });
}

/// The lines of [text] that carry content, in order.
List<String> nonEmptyLines(String text) => const LineSplitter()
    .convert(text)
    .where((line) => line.trim().isNotEmpty)
    .toList();
