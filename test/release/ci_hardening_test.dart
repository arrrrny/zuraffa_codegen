import 'dart:io';

import 'package:test/test.dart';

/// Issue #2297 — CI hardening regressions.
///
/// 1. `mutation-gate.yaml` must bind `${{ github.event.before }}` through a
///    step `env:` and never interpolate it into `run:` shell text (the
///    workflow's own comment: untrusted input reaches the shell only through
///    the environment).
/// 2/3. `scripts/deps_autoupdate.sh` must scope its floor-bump rewrite to the
///    `dependencies:`/`dev_dependencies:` blocks (never `dependency_overrides`
///    or another section) and must clean up its issue-body temp file on every
///    exit, including a failed mint. These run the REAL script against a
///    fixture pubspec with the pub.dev API, `dart` and `gh` stubbed — only
///    external boundaries are stubbed, the script under test runs unmodified.
void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('zcg2297'));
  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  String read(String rel) =>
      File('${Directory.current.path}/$rel').readAsStringSync();

  /// Indices of lines that are content of a `run: |` block.
  List<int> runBlockLines(String yaml) {
    final lines = yaml.split('\n');
    final inRun = <bool>[for (final _ in lines) false];
    var runIndent = -1;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (runIndent < 0) {
        final m = RegExp(r'^(\s*)run:\s*\|').firstMatch(line);
        if (m != null) runIndent = m.group(1)!.length;
      } else {
        if (line.trim().isEmpty) continue;
        final lead = line.length - line.trimLeft().length;
        if (lead <= runIndent) {
          runIndent = -1; // block ended; this line starts a new key
          continue;
        }
        inRun[i] = true;
      }
    }
    return [
      for (var i = 0; i < lines.length; i++)
        if (inRun[i]) i,
    ];
  }

  test('mutation-gate.yaml binds github.event.before in env, never in run:', () {
    final yaml = read('.github/workflows/mutation-gate.yaml');
    final runLines = runBlockLines(yaml);
    final runSet = runLines.toSet();

    // Any interpolation of github.event.* must live OUTSIDE every run block.
    final offenders = <String>[];
    for (var i = 0; i < yaml.split('\n').length; i++) {
      final line = yaml.split('\n')[i];
      if (line.contains(r'${{ github.event.') && runSet.contains(i)) {
        offenders.add('line ${i + 1}: $line');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'github.event.* interpolated inside run: (shell injection):\n'
          '${offenders.join('\n')}',
    );

    // Not vacuous: the before sha must still be bound, through the environment.
    final envLines = yaml.split('\n').where((l) => l.contains('EVENT_BEFORE'));
    expect(envLines, isNotEmpty, reason: 'EVENT_BEFORE must be bound via env:');
    expect(
      yaml,
      contains(r'base="$EVENT_BEFORE"'),
      reason: 'the run must read EVENT_BEFORE from the environment',
    );
  });

  // --- deps_autoupdate.sh integration (real script, stubbed boundaries) ---

  /// A `python3` wrapper that serves pub.dev package metadata from
  /// FAKE_LATEST (`name=version,...`) and then runs the script on stdin —
  /// the same way the script invokes "$PYTHON" - <pubspec> <<'PY'.
  String writePythonStub() {
    final stub = File('${tmp.path}/python_stub')
      ..writeAsStringSync('''
#!/usr/bin/env python3
import sys, os, io, json, urllib.request
fake = {}
for pair in filter(None, (os.environ.get('FAKE_LATEST') or '').split(',')):
    k, _, v = pair.partition('=')
    fake[k] = v
_real = urllib.request.urlopen
class _Resp(io.BytesIO):
    def __enter__(self): return self
    def __exit__(self, *a): return False
def _urlopen(url, *a, **k):
    if '/api/packages/' in url:
        name = url.split('/api/packages/')[1].split('/')[0]
        if name not in fake:
            raise OSError('no fake version for ' + name)
        return _Resp(json.dumps({'latest': {'version': fake[name]}}).encode())
    return _real(url, *a, **k)
urllib.request.urlopen = _urlopen
sys.argv = [sys.argv[1]] + sys.argv[2:]
exec(compile(sys.stdin.read(), '<stdin>', 'exec'), {'__name__': '__main__'})
''');
    Process.runSync('chmod', ['+x', stub.path]);
    return stub.path;
  }

  /// A `dart` stub that succeeds (the script only calls it for `pub get`
  /// after a bump) and a `gh` stub that fails every invocation.
  Map<String, String> stubs({bool ghFails = false}) {
    final bin = Directory('${tmp.path}/bin')..createSync();
    final dart = File('${bin.path}/dart')
      ..writeAsStringSync('#!/bin/sh\nexit 0\n');
    Process.runSync('chmod', ['+x', dart.path]);
    final env = <String, String>{
      'PYTHON': writePythonStub(),
      'PATH': '${bin.path}:${Platform.environment['PATH'] ?? ''}',
    };
    if (ghFails) {
      final gh = File('${bin.path}/gh')
        ..writeAsStringSync('#!/bin/sh\nexit 1\n');
      Process.runSync('chmod', ['+x', gh.path]);
    }
    return env;
  }

  File writePubspec(String body) =>
      File('${tmp.path}/pubspec.yaml')..writeAsStringSync(body);

  /// Installs a copy of the real `deps_autoupdate.sh` inside the fixture, so
  /// the script's ROOT (derived from its own path) is the fixture and it
  /// operates on the fixture pubspec — never the checkout's.
  void installScript() {
    Directory('${tmp.path}/scripts').createSync(recursive: true);
    File('${Directory.current.path}/scripts/deps_autoupdate.sh')
        .copySync('${tmp.path}/scripts/deps_autoupdate.sh');
  }

  test('deps_autoupdate scopes the floor bump to dependency blocks and '
      'leaves dependency_overrides untouched', () {
    writePubspec('''
name: fixture
version: 1.0.0
dependencies:
  foo: ^1.0.0
dev_dependencies:
  bar: ^2.0.0
dependency_overrides:
  foo: ^1.0.0
  bar: ^2.0.0
''');
    final env = stubs();
    installScript();
    final r = Process.runSync(
      'bash',
      ['${tmp.path}/scripts/deps_autoupdate.sh', '--no-issue'],
      environment: {...env, 'FAKE_LATEST': 'foo=1.5.0,bar=2.3.0'},
    );
    expect(
      r.exitCode,
      0,
      reason: 'autoupdate must succeed:\n${r.stdout}\n${r.stderr}',
    );
    final out = File('${tmp.path}/pubspec.yaml').readAsStringSync();
    // The scoped bumps land in the dependency blocks…
    expect(out, contains('  foo: ^1.5.0\n'));
    expect(out, contains('  bar: ^2.3.0\n'));
    // …and never in dependency_overrides (the unscoped-regex defect).
    expect(
      out,
      contains('  foo: ^1.0.0\n'),
      reason: 'dependency_overrides foo must not be bumped:\n$out',
    );
    expect(
      out,
      contains('  bar: ^2.0.0\n'),
      reason: 'dependency_overrides bar must not be bumped:\n$out',
    );
  });

  test('deps_autoupdate cleans its issue-body temp file when the mint is '
      'interrupted', () async {
    writePubspec('''
name: fixture
version: 1.0.0
dependencies:
  foo: ^1.0.0
''');
    installScript();
    final bin = Directory('${tmp.path}/bin')..createSync();
    // The mint stub signals that it is inside the window between mktemp and
    // the trailing rm, then blocks: killing the script there must not leave
    // the body file behind (the current script has no trap and leaks).
    final marker = File('${tmp.path}/mint_started');
    final gh = File('${bin.path}/gh')
      ..writeAsStringSync(
        '#!/bin/sh\n'
        'case "\$1 \$2" in\n'
        '  "issue create") echo started >> "${marker.path}"; sleep 30; exit 0;;\n'
        'esac\n'
        'exit 1\n',
      );
    Process.runSync('chmod', ['+x', gh.path]);
    final tmpdir = Directory('${tmp.path}/tmphome')..createSync();
    final proc = Process.start(
      'bash',
      ['${tmp.path}/scripts/deps_autoupdate.sh'],
      environment: {
        'PYTHON': writePythonStub(),
        'PATH': '${bin.path}:${Platform.environment['PATH'] ?? ''}',
        'TMPDIR': tmpdir.path,
        'FAKE_LATEST': 'foo=2.0.0', // breaking → the issue-mint path
      },
    );
    var waited = 0;
    while (!marker.existsSync() && waited < 10000) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      waited += 10;
    }
    expect(marker.existsSync(), isTrue, reason: 'the mint should have started');
    final process = await proc;
    process.kill(ProcessSignal.sigterm);
    final exit = await process.exitCode;
    expect(exit, isNot(0), reason: 'an interrupted mint must not exit 0');
    final leftovers = tmpdir
        .listSync()
        .whereType<File>()
        .map((f) => f.path)
        .toList();
    expect(
      leftovers,
      isEmpty,
      reason: 'the issue-body temp file leaked on interrupt:\n$leftovers',
    );
  });
}
