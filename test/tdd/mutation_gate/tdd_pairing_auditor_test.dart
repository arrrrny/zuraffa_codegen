import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/tdd/mutation_gate/tdd_pairing_auditor.dart';

/// RED-first coverage for [TddPairingAuditor]: every non-generated Dart file in
/// `lib/src/` must have a paired `test/<path>_test.dart` that actually asserts
/// (`test(...)` / `group(...)`). A missing pair, an empty test, or a generated
/// file is classified exactly, and `--all` mode scans the whole tree while the
/// default scans only the changed files.
void main() {
  late Directory ws;

  setUp(() {
    ws = Directory.systemTemp.createTempSync('zfa-pairing-');
  });

  tearDown(() {
    if (ws.existsSync()) ws.deleteSync(recursive: true);
  });

  void write(String rel, String body) {
    final f = File(p.join(ws.path, rel));
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(body);
  }

  test('a paired source + asserting test passes', () {
    write('lib/src/foo.dart', 'class Foo {}\n');
    write(
      'test/foo_test.dart',
      "import 'package:test/test.dart';\n"
          "void main() { test('foo', () { expect(1, 1); }); }\n",
    );

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isTrue);
    expect(r.findings, isEmpty);
    expect(r.checked, 1);
  });

  test('a source with no paired test file is a HIGH finding', () {
    write('lib/src/bar.dart', 'class Bar {}\n');

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isFalse);
    expect(r.findings, hasLength(1));
    expect(r.findings.single.severity, PairingSeverity.high);
    expect(r.findings.single.source, 'lib/src/bar.dart');
    expect(r.findings.single.message, contains('no paired test'));
  });

  test('a paired test with no test()/group() assertion is a HIGH finding', () {
    write('lib/src/baz.dart', 'class Baz {}\n');
    write(
      'test/baz_test.dart',
      "void main() { print('no assertions here'); }\n",
    );

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isFalse);
    expect(r.findings.single.severity, PairingSeverity.high);
    expect(r.findings.single.message, contains('assert'));
    // Pin the exact operator phrasing so a `/`->`*` mutation cannot survive.
    expect(r.findings.single.message, contains('test()/group()'));
  });

  test('every generated extension (.g/.zfa/.zorphy .dart) is skipped', () {
    write('lib/src/gen.g.dart', 'part of;\n');
    write('lib/src/gen.zfa.dart', 'part of;\n');
    write('lib/src/gen.zorphy.dart', 'part of;\n');

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isTrue);
    expect(r.checked, 0);
  });

  test('auditChanged only checks the files named in the diff', () {
    write('lib/src/changed.dart', 'class Changed {}\n');
    write('lib/src/untouched.dart', 'class Untouched {}\n');

    final r = TddPairingAuditor(repoRoot: ws.path)
        .auditChanged(changed: ['lib/src/changed.dart']);

    expect(r.checked, 1);
    expect(r.findings.single.source, 'lib/src/changed.dart');
  });

  test('a non-lib/src path in the changed set is ignored', () {
    final r = TddPairingAuditor(repoRoot: ws.path)
        .auditChanged(changed: ['bin/tool.dart', 'README.md']);

    expect(r.checked, 0);
    expect(r.ok, isTrue);
  });

  test('a deleted source in the changed set is not a pairing violation', () {
    // `git diff --name-only` keeps removed paths, so a source the author
    // deleted reaches the auditor with no file behind it — and no test the
    // author could write would satisfy the pair.
    final r = TddPairingAuditor(repoRoot: ws.path)
        .auditChanged(changed: ['lib/src/removed.dart']);

    expect(r.checked, 0);
    expect(r.ok, isTrue);
    expect(r.findings, isEmpty);
  });

  // --- #2047: _asserts must not count a bare test()/group()/testWidgets()
  // scaffold as an assertion, must recognise the real assertion calls, and
  // must fail closed (return false) on a file that does not parse. ---

  test('an empty test() scaffold is not an assertion', () {
    write('lib/src/empty.dart', 'class Empty {}\n');
    write(
      'test/empty_test.dart',
      "import 'package:test/test.dart';\n"
          "void main() { test('does nothing', () {}); }\n",
    );

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isFalse);
    expect(r.findings.single.source, 'lib/src/empty.dart');
    expect(r.findings.single.message, contains('assert'));
  });

  test('an empty testWidgets() scaffold is not an assertion either', () {
    write('lib/src/emptyw.dart', 'class EmptyW {}\n');
    write(
      'test/emptyw_test.dart',
      "import 'package:test/test.dart';\n"
          "void main() { testWidgets('does nothing', (t) async {}); }\n",
    );

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(r.ok, isFalse);
    expect(r.findings.single.source, 'lib/src/emptyw.dart');
  });

  test('expectLater / fail / verify / verifyNever / throwsA credit an assertion', () {
    // Each fixture carries one of the calls the OLD _asserts did not count, and
    // nothing the old code treated as an assertion (a bare test()/group() or a
    // bare expect()), so it is a clean discriminator.
    final bodies = <String>[
      "import 'package:test/test.dart';\nvoid main() { expectLater(1, 1); }\n",
      "import 'package:test/test.dart';\nvoid main() { fail('boom'); }\n",
      "import 'package:test/test.dart';\nvoid main() { verify(mock).called(1); }\n",
      "import 'package:test/test.dart';\nvoid main() { verifyNever(mock).called(1); }\n",
      "import 'package:test/test.dart';\nvoid main() { throwsA(isA<Error>()); }\n",
    ];
    for (var i = 0; i < bodies.length; i++) {
      write('lib/src/pos$i.dart', 'class Pos$i {}\n');
      write('test/pos${i}_test.dart', bodies[i]);
    }

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();

    expect(
      r.ok,
      isTrue,
      reason:
          'each fixture must credit an assertion: '
          '${r.findings.map((f) => f.message).join(' | ')}',
    );
    expect(r.checked, bodies.length);
  });

  test('a syntax-broken paired test is a finding, not a crash', () {
    write('lib/src/broken.dart', 'class Broken {}\n');
    write(
      'test/broken_test.dart',
      "import 'package:test/test.dart';\n"
          "void main() { test('x', () { expect(1, 1); }\n", // unbalanced brace
    );

    // Must return a finding and must NOT throw out of the audit.
    expect(
      () => TddPairingAuditor(repoRoot: ws.path).auditAll(),
      returnsNormally,
    );

    final r = TddPairingAuditor(repoRoot: ws.path).auditAll();
    expect(r.ok, isFalse);
    expect(r.findings.single.source, 'lib/src/broken.dart');
    expect(r.findings.single.message, contains('assert'));
  });
}
