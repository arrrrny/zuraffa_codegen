import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';

void main() {
  group('isGeneratedPart', () {
    test('accepts the three suffixes the builders write in place', () {
      expect(isGeneratedPart('lib/src/a/b.zorphy.dart'), isTrue);
      expect(isGeneratedPart('lib/src/a/b.g.dart'), isTrue);
      expect(isGeneratedPart('lib/src/a/b.zfa.dart'), isTrue);
    });

    test('accepts a part in a nested directory or at the package root', () {
      expect(isGeneratedPart('lib/src/deep/er/nested.zorphy.dart'), isTrue);
      expect(isGeneratedPart('b.zfa.dart'), isTrue);
    });

    test('rejects hand-written source, including names that merely resemble output', () {
      expect(isGeneratedPart('lib/src/a/b.dart'), isFalse);
      expect(isGeneratedPart('lib/src/a/g.dart'), isFalse);
      expect(isGeneratedPart('lib/src/a/b.zorphy.dart.bak'), isFalse);
      expect(isGeneratedPart('lib/src/a/b_zorphy.dart'), isFalse);
      expect(isGeneratedPart('lib/src/a/b.g.dartx'), isFalse);
      // A prefix match must not count: the suffix is anchored to the end.
      expect(isGeneratedPart('lib/src/a/b.g.dart/extra.dart'), isFalse);
    });
  });

  group('normalizeSeparators', () {
    test('rewrites Windows separators so a POSIX and a Windows walk agree', () {
      expect(normalizeSeparators(r'lib\src\a\b.dart'), 'lib/src/a/b.dart');
      expect(normalizeSeparators('lib/src/a/b.dart'), 'lib/src/a/b.dart');
    });

    test('leaves a path with no separator untouched', () {
      expect(normalizeSeparators('b.dart'), 'b.dart');
      expect(normalizeSeparators(''), '');
    });
  });

  group('pairedTestPath', () {
    test('maps lib/src/<stem>.dart to test/<stem>_test.dart', () {
      expect(pairedTestPath('lib/src/a/b.dart'), 'test/a/b_test.dart');
      expect(
        pairedTestPath(
          'lib/src/core/builder/factories/repository_factory.dart',
        ),
        'test/core/builder/factories/repository_factory_test.dart',
      );
    });

    test('normalizes Windows separators before mapping', () {
      expect(pairedTestPath(r'lib\src\a\b.dart'), 'test/a/b_test.dart');
    });

    test('maps a top-level lib/<file>.dart to test/<file>_test.dart', () {
      // #2047 regression: top-level libraries were silently skipped by the
      // pairing gate. The mapping works; a pure export barrel is excluded from
      // `findUnpairedSources` by its explicit allowlist, not by a null here.
      expect(pairedTestPath('lib/builder.dart'), 'test/builder_test.dart');
      expect(
        pairedTestPath('lib/tdd_verify.dart'),
        'test/tdd_verify_test.dart',
      );
    });

    test(
      'demands no pairing outside lib/ (bin/, test/, lib/srcx/ are not units)',
      () {
        expect(pairedTestPath('bin/zfa.dart'), isNull);
        expect(pairedTestPath('test/a/b_test.dart'), isNull);
        // lib/srcx/ is a sibling directory of lib/src/, not lib/src/ itself and
        // not a top-level lib file — still no pairing.
        expect(pairedTestPath('lib/srcx/b.dart'), isNull);
      },
    );

    test('normalizes a Windows top-level path before mapping', () {
      expect(pairedTestPath(r'lib\builder.dart'), 'test/builder_test.dart');
      expect(
        pairedTestPath(r'lib\tdd_verify.dart'),
        'test/tdd_verify_test.dart',
      );
    });

    test('demands no pairing for generated output', () {
      expect(pairedTestPath('lib/src/a/b.zorphy.dart'), isNull);
      expect(pairedTestPath('lib/src/a/b.g.dart'), isNull);
      expect(pairedTestPath('lib/src/a/b.zfa.dart'), isNull);
    });

    test('demands no pairing for a non-Dart file', () {
      expect(pairedTestPath('lib/src/a/b.yaml'), isNull);
      expect(pairedTestPath('lib/src/a/b'), isNull);
    });
  });

  group('findUnpairedSources', () {
    late Directory root;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zfa_pairing_');
    });

    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    void write(String relative, [String contents = '// fixture\n']) {
      final file = File(p.join(root.path, relative));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(contents);
    }

    test('walks a directory and reports only sources with no paired test', () {
      write('lib/src/a/paired.dart');
      write('test/a/paired_test.dart');
      write('lib/src/a/orphan.dart');

      expect(findUnpairedSources(root.path, <String>['lib/src']), <String>[
        'lib/src/a/orphan.dart',
      ]);
    });

    test('excludes generated output from pairing', () {
      write('lib/src/a/thing.zorphy.dart');
      write('lib/src/a/code.g.dart');
      write('lib/src/a/exploded.zfa.dart');

      expect(findUnpairedSources(root.path, <String>['lib/src']), isEmpty);
    });

    test(
      'reports an unpaired top-level lib/ file and does not demand a part test',
      () {
        write('lib/foo.dart', 'library foo;\n');
        write('lib/foo_part.dart', "part of 'foo';\n");
        write(
          'test/foo_test.dart',
          "import 'package:test/test.dart';\n"
              "void main() { test('foo', () { expect(1, 1); }); }\n",
        );
        write('lib/top.dart'); // unpaired top-level, not a part

        // #2047 regression: scanning `lib` must report the genuinely unpaired
        // top-level file. The `part of` file is not its own pairing unit (it is
        // exercised by the paired library `foo`), so it is not reported.
        expect(findUnpairedSources(root.path, <String>['lib']), <String>[
          'lib/top.dart',
        ]);
      },
    );

    test(
      'pairs a single-file entry, which is how a shard declares its slice',
      () {
        write('lib/src/a/sharded.dart');
        write('lib/src/a/unrelated.dart');

        expect(
          findUnpairedSources(root.path, <String>['lib/src/a/sharded.dart']),
          <String>['lib/src/a/sharded.dart'],
        );

        write('test/a/sharded_test.dart');
        expect(
          findUnpairedSources(root.path, <String>['lib/src/a/sharded.dart']),
          isEmpty,
        );
        // The unrelated sibling was never in the entry, so it stays unreported.
        expect(
          findUnpairedSources(root.path, <String>['lib/src/a/sharded.dart']),
          isNot(contains('lib/src/a/unrelated.dart')),
        );
      },
    );

    test('reports in sorted order, so the gate output is deterministic', () {
      for (final name in <String>['zebra', 'alpha', 'middle']) {
        write('lib/src/a/$name.dart');
      }

      expect(findUnpairedSources(root.path, <String>['lib/src']), <String>[
        'lib/src/a/alpha.dart',
        'lib/src/a/middle.dart',
        'lib/src/a/zebra.dart',
      ]);
    });

    test('skips an entry that names nothing on disk', () {
      expect(
        findUnpairedSources(root.path, <String>['lib/src/missing']),
        isEmpty,
      );
    });

    test('ignores a non-Dart file and a directory-less file entry', () {
      write('lib/src/a/notes.txt');
      write('lib/src/a/generator.dart');

      expect(findUnpairedSources(root.path, <String>['lib/src']), <String>[
        'lib/src/a/generator.dart',
      ]);
    });

    test('an allowlisted source is excluded from the unpaired report', () {
      write('lib/a.dart'); // unpaired, not allowlisted
      write('lib/builder.dart'); // unpaired, but allowlisted

      expect(
        findUnpairedSources(
          root.path,
          <String>['lib'],
          allowlist: {'lib/builder.dart'},
        ),
        <String>['lib/a.dart'],
      );
    });
  });
}
