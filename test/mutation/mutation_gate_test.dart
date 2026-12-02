import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';

/// ZCG-001 / issue #35 — the up-front `mutation_gate`.
///
/// Two capabilities, both fail-closed:
///   1. TDD file-pairing — every `lib/src/**.dart` has a paired `test/**_test.dart`.
///   2. A bounded, deterministic mutation runner driven by `mutation-scope.xml`.
void main() {
  group('parseMutationConfig', () {
    test('reads target dirs and the test command from the xml', () {
      const xml = '''
<mutation-test>
  <targets>
    <target>lib/src/mutation</target>
    <target>lib/src/core/ast</target>
  </targets>
  <test-command>dart test test/mutation</test-command>
</mutation-test>
''';
      final c = parseMutationConfig(xml);
      expect(c.targetDirs, ['lib/src/mutation', 'lib/src/core/ast']);
      expect(c.testCommand, 'dart test test/mutation');
    });

    test('a config with no target is rejected', () {
      expect(
        () => parseMutationConfig('<mutation-test></mutation-test>'),
        throwsA(isA<MutationConfigError>()),
      );
    });

    test('a config with no test command is rejected', () {
      expect(
        () => parseMutationConfig(
          '<mutation-test><targets><target>lib/src/x</target></targets>'
          '</mutation-test>',
        ),
        throwsA(isA<MutationConfigError>()),
      );
    });
  });

  group('pairedTestPath', () {
    test('lib/src/a/b.dart -> test/a/b_test.dart', () {
      expect(pairedTestPath('lib/src/a/b.dart'), 'test/a/b_test.dart');
    });
    test('lib/src/mutation/mutation_gate.dart maps to its mirror', () {
      expect(
        pairedTestPath('lib/src/mutation/mutation_gate.dart'),
        'test/mutation/mutation_gate_test.dart',
      );
    });
    test('a non-src lib file is not required to pair', () {
      expect(pairedTestPath('lib/tdd_verify.dart'), isNull);
    });
  });

  group('findUnpairedSources', () {
    late Directory ws;
    setUp(() {
      ws = Directory.systemTemp.createTempSync('zfa-mgate-');
      _write(ws, 'lib/src/a/one.dart', 'void one() {}');
      _write(ws, 'test/a/one_test.dart', 'void main() {}');
      _write(ws, 'lib/src/a/two.dart', 'void two() {}'); // no pair
    });
    tearDown(() {
      if (ws.existsSync()) ws.deleteSync(recursive: true);
    });

    test('reports only the source with no paired test', () {
      final unpaired = findUnpairedSources(ws.path, ['lib/src']);
      expect(unpaired, ['lib/src/a/two.dart']);
    });

    test('a fully paired tree reports nothing', () {
      _write(ws, 'test/a/two_test.dart', 'void main() {}');
      expect(findUnpairedSources(ws.path, ['lib/src']), isEmpty);
    });
  });

  group('enumerateMutants', () {
    test('flips a boolean literal', () {
      final m = enumerateMutants('f.dart', 'var x = true;');
      expect(m, hasLength(1));
      expect(m.single.from, 'true');
      expect(m.single.to, 'false');
      expect(m.single.line, 1);
    });
    test('swaps an equality operator', () {
      final m = enumerateMutants('f.dart', 'if (a == b) {}');
      expect(m.single.from, '==');
      expect(m.single.to, '!=');
    });
    test('a line with nothing to mutate yields no mutant', () {
      expect(enumerateMutants('f.dart', 'var x = 1;'), isEmpty);
    });
    test('a token in a trailing line comment is not mutated', () {
      expect(enumerateMutants('f.dart', 'var x = 1; // true is nice'), isEmpty);
      expect(enumerateMutants('f.dart', 'var y = 2; /* false */'), isEmpty);
    });
    test('a token in a block-comment tail spanning lines is not mutated', () {
      const src = 'var x = 1; /* == opening\n still == comment */ var z = 2;';
      // The `==` inside the block comment is blanked; `var z = 2;` is not
      // opened by a quote, so nothing on either line is a mutant.
      expect(enumerateMutants('f.dart', src), isEmpty);
    });
    test('a token in a string is not mutated, even a raw string', () {
      expect(enumerateMutants('f.dart', "var s = 'true';"), isEmpty);
      expect(enumerateMutants('f.dart', 'var s = "a == b";'), isEmpty);
      expect(enumerateMutants('f.dart', r"var s = r'true';"), isEmpty);
    });
    test('a raw string ends at its quote, so later code is still mutated', () {
      // In a raw string `\` does not escape: r'C:\' closes at the quote after
      // the backslash, so the `true` that follows is real code.
      final m = enumerateMutants('f.dart', r"var s = r'C:\'; var t = true;");
      expect(m.map((x) => x.from), ['true']);
    });
    test('a token in a triple-quoted string is not mutated', () {
      const src = '''
var s = """
== true
""";
''';
      expect(enumerateMutants('f.dart', src), isEmpty);
    });
    test('only the first hit of an operator on a line is emitted', () {
      final m = enumerateMutants('f.dart', 'if (a == b || c == d) {}');
      expect(m, hasLength(1));
      expect(m.single.from, '==');
      expect(m.single.line, 1);
    });
    test('a trailing comment does not hide a real operator before it', () {
      final m = enumerateMutants('f.dart', 'if (a == b) {} // == in a comment');
      expect(m, hasLength(1));
      expect(m.single.from, '==');
    });
    test('a string does not hide a real operator after it', () {
      final m = enumerateMutants('f.dart', 'if (s == "x") { var t = true; }');
      expect(m.map((x) => x.from), containsAll(['==', 'true']));
    });
    test('an escaped quote keeps the code after the string real', () {
      final m = enumerateMutants('f.dart', "var s = 'ab\\'c'; var t = true;");
      expect(m.map((x) => x.from), ['true']);
    });
    test('an escaped quote does not end the string early', () {
      expect(enumerateMutants('f.dart', "var s = 'ab\\'c == d';"), isEmpty);
    });
    test('a raw prefix needs a token boundary before the r', () {
      // `bar(` ends in an identifier char, so this is a call whose argument is
      // the string 'ab\' — the `==` is inside it and not mutated.
      expect(enumerateMutants('f.dart', "bar('ab\\'c == d');"), isEmpty);
    });
    test('a block comment closes and later code on the line is mutated', () {
      final m = enumerateMutants(
        'f.dart',
        'var x = 1; /* note */ var z = true;',
      );
      expect(m.map((x) => x.from), ['true']);
    });
    test('a token on a later line after a triple-quoted string is mutated', () {
      const src = 'var s = """\n== true\n""";\nvar t = true;';
      final m = enumerateMutants('f.dart', src);
      expect(m, hasLength(1));
      expect(m.single.from, 'true');
      expect(m.single.line, 4);
    });
    test('division and multiplication are not comment openers', () {
      expect(
        enumerateMutants('f.dart', 'var x = a / b; var t = true;'),
        hasLength(1),
      );
      expect(
        enumerateMutants('f.dart', 'var x = a * b; var t = true;'),
        hasLength(1),
      );
    });
    test('a multi-line block comment preserves the lines after it', () {
      const src = 'var a = 1; /* one\ntwo */ var t = true;';
      final m = enumerateMutants('f.dart', src);
      expect(m.single.from, 'true');
      expect(m.single.line, 2);
    });
    test('an escaped newline inside a string preserves the lines after it', () {
      const src = "var s = 'a\\\nb'; var t = true;";
      final m = enumerateMutants('f.dart', src);
      expect(m.single.from, 'true');
      expect(m.single.line, 2);
    });
    test('a closed raw string does not make the next string raw', () {
      const src = "var a = r'x'; var b = 'it\\'s == fine'; var c = true;";
      final m = enumerateMutants('f.dart', src);
      expect(m.map((x) => x.from), ['true']);
    });
    test('an r-string at the very start of a file is masked', () {
      const src = r"r'true' ; var x = true;";
      final m = enumerateMutants('f.dart', src);
      expect(m.map((x) => x.from), ['true']);
      expect(m.single.line, 1);
    });
    test(
      'a string literal of odd length closes and preserves line numbers',
      () {
        const src = "var s = 'abc';\nvar t = true;";
        final m = enumerateMutants('f.dart', src);
        expect(m, hasLength(1));
        expect(m.single.from, 'true');
        expect(m.single.line, 2);
        expect(applyMutant(src, m.single), "var s = 'abc';\nvar t = false;");
      },
    );
    test(
      'an apostrophe in a doc comment does not shift later line numbers',
      () {
        const src = "/// The app's bridge.\nvar x = true;";
        final m = enumerateMutants('f.dart', src);
        expect(m, hasLength(1));
        expect(m.single.from, 'true');
        expect(m.single.line, 2);
        expect(
          applyMutant(src, m.single),
          "/// The app's bridge.\nvar x = false;",
        );
      },
    );
  });

  group('runMutationGate (real, scoped)', () {
    test('--check-tdd-pairing pairs this gate module and flags a gap', () {
      // The gate's own source must be paired (the rule it enforces).
      final mine = checkTddPairing(Directory.current.path, [
        'lib/src/mutation',
      ]);
      expect(mine.unpaired, isEmpty, reason: 'the gate module must pair');

      // And it must detect a real gap in a fixture tree.
      final ws = Directory.systemTemp.createTempSync('zfa-mgate-pair-');
      _write(ws, 'lib/src/z/lonely.dart', 'void lonely() {}');
      final bad = checkTddPairing(ws.path, ['lib/src']);
      expect(bad.unpaired, ['lib/src/z/lonely.dart']);
      ws.deleteSync(recursive: true);
    });
  });

  group('applyMutant', () {
    test('replaces the first operator hit on the target line', () {
      const src = 'var a = true;\nvar b = false;\n';
      final m = enumerateMutants('f.dart', src).firstWhere((x) => x.line == 1);
      expect(applyMutant(src, m), 'var a = false;\nvar b = false;\n');
    });
    test('an out-of-range line returns the source unchanged', () {
      const src = 'var a = true;';
      final m = Mutant(file: 'f.dart', line: 9, from: 'true', to: 'false');
      expect(applyMutant(src, m), src);
    });
    test('a token that is only in a string is not mutated', () {
      const src = "var s = 'true';";
      final m = Mutant(file: 'f.dart', line: 1, from: 'true', to: 'false');
      expect(applyMutant(src, m), src);
    });
    test('a token only in a trailing comment is not mutated', () {
      const src = 'var x = 1; // true';
      final m = Mutant(file: 'f.dart', line: 1, from: 'true', to: 'false');
      expect(applyMutant(src, m), src);
    });
    test('a code token before a trailing comment is mutated', () {
      const src = 'var x = true; // true comment';
      final m = Mutant(file: 'f.dart', line: 1, from: 'true', to: 'false');
      expect(applyMutant(src, m), 'var x = false; // true comment');
    });
  });

  group('MutationReport.strictOk', () {
    test('ok only at zero survivors and clean pairing', () {
      const clean = PairingReport([]);
      expect(
        const MutationReport(
          total: 3,
          survived: 0,
          survivors: [],
          pairing: clean,
        ).strictOk,
        isTrue,
      );
      expect(
        const MutationReport(
          total: 3,
          survived: 1,
          survivors: ['x'],
          pairing: clean,
        ).strictOk,
        isFalse,
      );
      expect(
        const MutationReport(
          total: 0,
          survived: 0,
          survivors: [],
          pairing: PairingReport(['lib/src/a/b.dart']),
        ).strictOk,
        isFalse,
      );
    });
  });

  group('runMutationGate (end to end, grep-driven)', () {
    late Directory ws;
    setUp(() {
      ws = Directory.systemTemp.createTempSync('zfa-mgate-e2e-');
      // A nested target file proves recursive discovery; a paired test file
      // keeps pairing clean. The test command greps for a literal, so a
      // mutated literal is observed without a full Dart package.
      _write(ws, 'lib/src/deep/x.dart', 'bool a = true;\nbool b = false;\n');
      _write(ws, 'test/deep/x_test.dart', 'void main() {}');
    });
    tearDown(() {
      if (ws.existsSync()) ws.deleteSync(recursive: true);
    });

    test('counts a surviving mutant and restores the file', () {
      final config = MutationConfig(
        targetDirs: ['lib/src'],
        testCommand: "grep -q 'true' lib/src/deep/x.dart",
      );
      final r = runMutationGate(
        repoRoot: ws.path,
        config: config,
        sourceDirs: ['lib/src'],
      );
      // true->false on line 1 leaves no 'true' -> killed; false->true on line 2
      // keeps a 'true' -> survived.
      expect(r.total, 2);
      expect(r.survived, 1);
      expect(r.survivors.single, contains('false->true'));
      expect(r.strictOk, isFalse);
      // The original file is restored byte-for-byte.
      expect(
        File(p.join(ws.path, 'lib/src/deep/x.dart')).readAsStringSync(),
        'bool a = true;\nbool b = false;\n',
      );
    });

    test('a target with no mutants is a clean strict pass', () {
      final clean = Directory.systemTemp.createTempSync('zfa-mgate-clean-');
      _write(clean, 'lib/src/deep/y.dart', 'var n = 1;\n');
      _write(clean, 'test/deep/y_test.dart', 'void main() {}');
      final config = MutationConfig(
        targetDirs: ['lib/src'],
        testCommand: "grep -q 'n' lib/src/deep/y.dart",
      );
      final r = runMutationGate(
        repoRoot: clean.path,
        config: config,
        sourceDirs: ['lib/src'],
      );
      expect(r.total, 0);
      expect(r.strictOk, isTrue);
      clean.deleteSync(recursive: true);
    });
  });
}

void _write(Directory root, String rel, String body) {
  final f = File(p.join(root.path, rel));
  f.parent.createSync(recursive: true);
  f.writeAsStringSync(body);
}
