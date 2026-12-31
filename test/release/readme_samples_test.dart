import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../support/file_matchers.dart';

/// The README code-sample gate (issue #162).
///
/// `package:snippets` keeps an **annotated** fence — a code block whose info
/// string reads `dart @example <path>#<region>` — byte-identical to the source
/// region it cites; `dart run snippets validate` in CI is that half. Two gaps
/// are this suite's job, because both are silent:
///
///   - a `dart` fence with **no** `@example` info string is invisible to the
///     tool, so it drifts from the API it documents. The README is a reader's
///     first contact with `zfa`, which is exactly the confidently-wrong
///     documentation #162 exists to stop.
///   - a `bash` transcript is not `snippets`' business at all. A documented
///     command is either **run for real** below or declared illustrative with
///     the reason it cannot be run, so adding a command here forces that
///     decision instead of shipping a transcript nobody ever executed.
///
/// The parser is a plain line scan rather than a markdown parser: the README's
/// fences are all top-level ```-delimited blocks, and this package has no
/// markdown dependency to read them with.
void main() {
  final fences = _fences(_readme());

  group('README code fences', () {
    test('every dart fence is annotated, and its region exists', () {
      final dart = fences.where((fence) => fence.language == 'dart').toList();
      expect(
        dart,
        isNotEmpty,
        reason:
            'the README documents no Dart sample, so `dart run snippets '
            'validate` checks nothing at all',
      );

      for (final fence in dart) {
        final match = _annotation.firstMatch(fence.info);
        expect(
          match,
          isNotNull,
          reason:
              'this fence\'s info string is `${fence.info}` — not `dart '
              '@example <path>#<region>` — so `snippets` never checks it and '
              'it drifts from the real API in silence:\n${fence.body}',
        );

        final path = match!.group(1)!;
        final source = File(path);
        expect(
          source,
          isFile,
          reason:
              'the fence cites `$path`, which is resolved from README.md — '
              'there is no such file in this checkout',
        );

        final region = match.group(2);
        if (region == null) continue;
        final text = source.readAsStringSync();
        for (final marker in ['#region', '#endregion']) {
          expect(
            text,
            contains('// $marker $region'),
            reason:
                '`$path` has no `// $marker $region` marker for the region '
                'the fence cites',
          );
        }
      }
    });

    test('every bash transcript is run here or declared illustrative', () {
      final commands = <String>{};
      for (final fence in fences) {
        if (fence.language != 'bash') continue;
        for (final line in const LineSplitter().convert(fence.body)) {
          final command = _command(line);
          if (command != null) commands.add(command);
        }
      }
      expect(
        commands,
        isNotEmpty,
        reason: 'the README documents no runnable command',
      );

      expect(
        commands.difference(_transcripts.keys.toSet()),
        isEmpty,
        reason:
            'a documented command is neither executed by this suite nor '
            'declared illustrative in _transcripts — decide which it is: a '
            'test that really runs it, or a reason CI cannot',
      );
      expect(
        _transcripts.keys.toSet().difference(commands),
        isEmpty,
        reason:
            'a declared command is gone from the README; drop its row from '
            '_transcripts',
      );
    });

    test('the documented `catalog --json` transcript runs', () async {
      final result = await _zfa(['catalog', '--json']);
      expect(result.exitCode, 0, reason: 'stderr:\n${result.stderr}');

      final catalog = jsonDecode(result.stdout as String);
      expect(catalog, isA<Map<String, Object?>>());
      // The surface the example tour and the `zuraffa_catalog` MCP tool read:
      // the registry plus the symbol lists derived from the resolved input. A
      // missing key is a catalog an agent cannot query.
      expect(
        (catalog as Map<String, Object?>).keys,
        containsAll(const [
          'plugins',
          'capabilities',
          'contractIds',
          'entities',
          'fields',
          'repositories',
          'datasources',
          'services',
          'providers',
          'routes',
        ]),
      );
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('the documented `proof check` transcript runs', () async {
      final result = await _zfa(['proof', 'check']);
      expect(result.exitCode, 0, reason: 'stderr:\n${result.stderr}');
      expect(result.stdout as String, contains('PASS: zfa proof check'));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('every command registered in bin/zfa.dart is listed in the README Commands table', () {
      final registered = _registeredCommands(
        File('bin/zfa.dart').readAsStringSync(),
      );
      final documented = _readmeCommands(_readme());

      final missing = registered.difference(documented);
      expect(
        missing,
        isEmpty,
        reason:
            'these commands are registered in bin/zfa.dart but have no row in '
            'README.md\'s Commands table: ${missing.join(', ')}',
      );
    });
  });
}

/// Every command line in README.md's `bash` fences, and what runs it.
///
/// [_executed] rows are run for real by this suite. Every other row names the
/// reason CI cannot run it and the suite that pins the same contract instead —
/// an illustrative transcript is accounted for, never just unrun.
const Map<String, String> _transcripts = {
  'dart pub global activate zuraffa_codegen':
      'illustrative: activates into a '
      'host\'s shared pub cache (pub.dev network + global state); the '
      '`executables:` declaration it installs is pinned by '
      'test/cli/zfa_executable_test.dart',
  'zfa --version':
      'illustrative: needs the global activation above; '
      'test/cli/version_command_test.dart pins the same version contract',
  'zfa_codegen --version':
      'illustrative: the second published alias, same '
      'reason as `zfa --version`',
  'dart pub global deactivate zuraffa':
      'illustrative: mutates a host\'s '
      'global activations',
  'zfa doctor --strict':
      'illustrative: it inspects this host\'s PATH; '
      'test/cli/path_shadow_test.dart pins the shadow verdict it reports',
  'dart run zuraffa_codegen:zfa init my_app':
      'illustrative: writes an app and '
      'runs `dart pub get` against pub.dev (it writes pubspec.lock and '
      '.dart_tool); test/cli/init_command_test.dart runs it hermetically',
  'dart run zuraffa_codegen:zfa catalog --json': _executed,
  'dart run zuraffa_codegen:zfa proof check': _executed,
  'dart run zuraffa_codegen:zfa verify':
      'illustrative: runs `dart pub get` + '
      '`analyze` + `test` on the scaffold; test/cli/verify_command_test.dart',
  'dart run zuraffa_codegen:zfa self-host --all':
      'illustrative: emits and '
      'lockstep-verifies the Layer 3 packages; test/self_host/ covers the '
      'emission and test/commands/self_host_command_test.dart the lockstep CLI',
  'dart run zuraffa_codegen:zfa migrate --path .':
      'illustrative: scans the '
      'working tree for v7 symbols; test/commands/migrate_command_test.dart '
      'runs it hermetically',
};

const String _executed = 'executed by this suite';

/// A fence info string that opens a snippet: `dart @example <path>#<region>`.
final RegExp _annotation = RegExp(r'^dart\s+@example\s+(\S+?)(?:#(\S+))?$');

/// The command on [line], or `null` for a blank line or a `#` comment.
///
/// A trailing `# note` is dropped: that is how every fence here annotates a
/// command, and no documented command carries a `#` inside an argument.
String? _command(String line) {
  final trimmed = line.trim();
  if (trimmed.isEmpty || trimmed.startsWith('#')) return null;
  return trimmed.split('#').first.trim();
}

/// Runs the documented command — `dart run zuraffa_codegen:zfa <args>` — the
/// way a consumer does, from the package root (`dart test`'s cwd), so a change
/// to the `executables:` declaration breaks here instead of in a reader's
/// terminal.
Future<ProcessResult> _zfa(List<String> args) => Process.run(
  Platform.resolvedExecutable,
  ['run', 'zuraffa_codegen:zfa', ...args],
  stdoutEncoding: utf8,
  stderrEncoding: utf8,
);

String _readme() => File('README.md').readAsStringSync();

/// The command names `bin/zfa.dart` registers, via its `..add(<Builder>Command)`
/// calls; the builder's camelCase name minus the `Command` suffix is the
/// kebab-case command (`selfHostCommand` → `self-host`).
Set<String> _registeredCommands(String binSource) {
  final builders = RegExp(r'\.\.add\((\w+?Command)\b')
      .allMatches(binSource)
      .map((m) => m.group(1)!)
      .toSet();
  return builders
      .map((b) => _kebab(b.substring(0, b.length - 'Command'.length)))
      .toSet();
}

/// camelCase → kebab-case: `selfHost` → `self-host`.
String _kebab(String name) => name
    .replaceAllMapped(
      RegExp(r'([a-z0-9])([A-Z])'),
      (m) => '${m.group(1)}-${m.group(2)}',
    )
    .toLowerCase();

/// The command names in README.md's `### Commands` table: the first
/// whitespace-delimited token of each row's backticked first cell
/// (`entity migrate <E> …` → `entity`).
Set<String> _readmeCommands(String readme) {
  final lines = const LineSplitter().convert(readme);
  final start = lines.indexWhere((l) => l.trim() == '### Commands');
  expect(
    start,
    greaterThanOrEqualTo(0),
    reason: 'README.md has no `### Commands` section to check',
  );
  var end = -1;
  for (var i = start + 1; i < lines.length; i++) {
    if (lines[i].trimLeft().startsWith('### ')) {
      end = i;
      break;
    }
  }
  final section = end == -1
      ? lines.sublist(start + 1)
      : lines.sublist(start + 1, end);

  final commands = <String>{};
  for (final raw in section) {
    final line = raw.trim();
    if (!line.startsWith('|')) continue;
    final cells = _cells(line);
    if (cells.length < 2) continue;
    final cell = cells[1].trim();
    final match = RegExp(r'^`([^`]+)`').firstMatch(cell);
    if (match == null) continue;
    commands.add(match.group(1)!.split(RegExp(r'\s+')).first);
  }
  return commands;
}

/// Splits a markdown table row into cells, honoring `\|` escapes so a
/// documented `check\|boundary\|skew` stays inside one cell.
List<String> _cells(String row) {
  final cells = <String>[];
  final buffer = StringBuffer();
  var escaped = false;
  for (final rune in row.runes) {
    final ch = String.fromCharCode(rune);
    if (escaped) {
      buffer.write(ch);
      escaped = false;
      continue;
    }
    if (rune == 0x5C) {
      // backslash
      buffer.write(ch);
      escaped = true;
      continue;
    }
    if (rune == 0x7C) {
      // pipe
      cells.add(buffer.toString());
      buffer.clear();
      continue;
    }
    buffer.write(ch);
  }
  cells.add(buffer.toString());
  return cells;
}

/// Every fenced code block in [markdown], in document order.
List<_Fence> _fences(String markdown) {
  final fences = <_Fence>[];
  String? info;
  final body = <String>[];
  for (final line in const LineSplitter().convert(markdown)) {
    if (line.trimLeft().startsWith('```')) {
      if (info == null) {
        info = line.trim().substring(3).trim();
        continue;
      }
      fences.add(_Fence(info, body.join('\n')));
      info = null;
      body.clear();
      continue;
    }
    if (info != null) body.add(line);
  }
  return fences;
}

/// One fenced code block: its info string and its content.
final class _Fence {
  _Fence(this.info, this.body);

  /// The info string, e.g. `dart @example example/bin/x.dart#entity`.
  final String info;

  /// The block's content, without its fences.
  final String body;

  /// The language the info string opens with (`dart`, `bash`, `yaml`, `text`).
  String get language => info.split(RegExp(r'\s+')).first;
}
