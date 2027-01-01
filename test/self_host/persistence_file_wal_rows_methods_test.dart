import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_file_wal_rows_emitters.dart';

/// Pairing test for [PersistenceFileWalRowsMethods] (AGENTS.md rule 11).
void main() {
  const factory = PersistenceFactory();

  test(
    'the rows driver carries its fold, append, read and compaction methods',
    () {
      final rows = factory.fileWalRows();
      final names = rows.methods.map((method) => method.name).toList();

      expect(names, contains('rows'));
      expect(names, contains('put'));
      expect(names, contains('erase'));
      expect(names, contains('compact'));
      expect(names, contains('_segment'));
    },
  );

  /// Every survivor the secondary mutation sweep filed for this part
  /// (`mutation-scope-di-bootstrap.xml`) is pinned here by its exact
  /// emitted fragment.
  test('the rows driver pins its WAL line accounting and warnings', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());
    int occurrences(String needle) =>
        RegExp(RegExp.escape(needle)).allMatches(source).length;

    expect(source, contains('(a read-only directory, a failed swap)'));
    // Each WalCorruption throw site carries its lineNumber/tornTail; the
    // two decode failures plus the two schema-validation failures from
    // issue #2038 = four sites, each occurrence must stay intact.
    expect(occurrences('lineNumber: number,'), 4);
    expect(occurrences('tornTail: tornTail,'), 4);
  });

  /// Issue #1455 (`builtin.and_0` on the serialized-chain cleanup): a turn
  /// ending must drop only its own tail entry, never a successor's.
  test('the serialized chain keeps a queued successor when a turn ends', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(
      source,
      contains(
        '(tailKey, tail) => tailKey == key && identical(tail, turn.future),',
      ),
    );
  });

  test('the serialization tail is cleared only for its own completed turn', () {
    // Mutation survivor: builtin.op.eq_0 at
    // lib/src/self_host/persistence_file_wal_rows_methods.dart:250 flips
    // `tailKey == key` to `tailKey != key`, so the completed tail is never
    // removed from `_tails`. Pin the emitted guard and forbid the inverted
    // form (issue #1457).
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(
      source,
      contains(
        '(tailKey, tail) => tailKey == key && identical(tail, turn.future),',
      ),
    );
    expect(
      source,
      isNot(
        contains(
          '(tailKey, tail) => tailKey != key && identical(tail, turn.future),',
        ),
      ),
    );
    // Issue #1456: `builtin.if.end_0` negates the `identical(tail, turn.future)`
    // half of the predicate; reject that flip so the survivor cannot return.
    expect(source, isNot(contains('&&!( identical(tail, turn.future))')));
  });

  test('the staging sequence is seeded per isolate, never from the clock', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(source, contains('_seedStagingSequence()'));
    expect(source, isNot(contains('microsecondsSinceEpoch')));
  });

  /// Issue #1459 (`builtin.arith.add_0`, line 397): the seed combines its two
  /// random halves with `+`; a `-` would let the starting point go negative.
  test('the staging sequence seed adds its two random halves', () {
    final source = CodeBuilderFactory.emit(factory.fileWalRows());

    expect(
      source,
      contains(
        'return random.nextInt(1 << 30) * (1 << 30) + '
        'random.nextInt(1 << 30);',
      ),
    );
    expect(
      source,
      isNot(
        contains(
          'return random.nextInt(1 << 30) * (1 << 30) - '
          'random.nextInt(1 << 30);',
        ),
      ),
    );
  });

  test(
    'the fold documents its strict decode of malformed UTF-8 (issue #2038)',
    () {
      final fold = factory.fileWalRows().methods.singleWhere(
        (method) => method.name == '_fold',
      );

      expect(
        fold.docs.join('\n'),
        contains(
          'bytes that are not valid UTF-8 raise [WalCorruption] instead of '
          'becoming replacement characters.',
        ),
      );
    },
  );

  group('the emitted driver hardens its file access (issue #2513)', () {
    /// Emits the real rows module into a throwaway package, resolves it, and
    /// runs [script] as `bin/check.dart`, exactly as the facade suite does.
    Future<ProcessResult> runDriver(String script) async {
      final temp = await Directory.systemTemp.createTemp('zcg_wal_hardening_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      final rowsOp = const PersistenceFactory()
          .emit(coreVersion: '8.0.0-dev.3')
          .firstWhere((op) => op.path.endsWith('persistent_rows.dart'));
      final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
      File('${lib.path}/persistent_rows.dart')
          .writeAsStringSync(rowsOp.content!);
      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: l3_wal_proof\n'
        'environment:\n'
        '  sdk: ^3.0.0\n',
      );
      Directory('${temp.path}/bin').createSync();
      File('${temp.path}/bin/check.dart').writeAsStringSync(script);
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'run',
        'bin/check.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted driver exited ${run.exitCode}:\n'
            '${run.stderr}\n${run.stdout}',
      );
      return run;
    }

    List<String> linesOf(ProcessResult run) =>
        (run.stdout as String).trim().split('\n');

    test('a collection name is one plain segment, never a path', () async {
      final run = await runDriver(r'''
import 'dart:convert';
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final root = Directory.systemTemp.createTempSync('wal_traversal_');
  final store = Directory('${root.path}/store')..createSync();
  final driver = FileWalRows(directoryPath: store.path);
  const names = <String>['../foo', '/abs', 'a/b', r'a\b', '', '.', '..', 'a\u0000b'];
  for (final name in names) {
    final operations = <String, Future<Object?> Function()>{
      'put': () => driver.put(name, 'k', <String, Object?>{'v': 1}),
      'rows': () => driver.rows(name),
      'erase': () => driver.erase(name, 'k'),
      'compact': () => driver.compact(name),
    };
    for (final entry in operations.entries) {
      var verdict = 'ACCEPTED';
      try {
        await entry.value();
      } on ArgumentError {
        verdict = 'REJECTED';
      } on Object catch (error) {
        verdict = 'OTHER:${error.runtimeType}';
      }
      stdout.writeln('${entry.key} ${jsonEncode(name)} $verdict');
    }
  }
  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.substring(root.path.length))
      .toList()
    ..sort();
  stdout.writeln('FILES=${files.join(',')}');
  root.deleteSync(recursive: true);
}
''');
      final lines = linesOf(run);
      expect(
        lines.where((line) => line.endsWith('ACCEPTED')),
        isEmpty,
        reason: 'every traversal input must be rejected:\n${lines.join('\n')}',
      );
      expect(
        lines.where((line) => line.contains('OTHER:')),
        isEmpty,
        reason: 'rejection must be an ArgumentError:\n${lines.join('\n')}',
      );
      expect(lines.last, 'FILES=');
    });

    test('a write racing a compaction is never lost', () async {
      final run = await runDriver(r'''
import 'dart:convert';
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final root = Directory.systemTemp.createTempSync('wal_race_');
  final dead = <String>[
    for (var i = 0; i < 2000; i++)
      jsonEncode(<String, Object?>{
        'key': 'same',
        'row': <String, Object?>{'pad': 'x' * 120},
      }),
  ].join('\n');
  for (var round = 0; round < 3; round++) {
    final dir = Directory('${root.path}/round$round')..createSync();
    File('${dir.path}/C.wal').writeAsStringSync('$dead\n');
    final driver = FileWalRows(directoryPath: dir.path);
    final replay = driver.rows('C');
    final writes = <Future<void>>[
      for (var i = 0; i < 20; i++)
        driver.put('C', 'new$i', <String, Object?>{'i': i}),
    ];
    await Future.wait(<Future<void>>[replay, ...writes]);
    final after = await FileWalRows(directoryPath: dir.path).rows('C');
    stdout.writeln(
      'ROUND$round=${after.where((row) => row['i'] != null).length}',
    );
  }
  root.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>['ROUND0=20', 'ROUND1=20', 'ROUND2=20']);
    });

    test('the staging file is unique and never left behind', () async {
      final run = await runDriver(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_staging_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  await driver.put('C', 'k2', <String, Object?>{'v': 2});
  final sentinel = File('${dir.path}/C.wal.tmp')..writeAsStringSync('SENTINEL');
  await driver.compact('C');
  stdout.writeln(
    'SENTINEL=${sentinel.existsSync() ? sentinel.readAsStringSync() : 'GONE'}',
  );
  final leftovers = dir
      .listSync()
      .whereType<File>()
      .map((file) => file.uri.pathSegments.last)
      .where((name) => name.endsWith('.tmp') && name != 'C.wal.tmp')
      .toList()
    ..sort();
  stdout.writeln('LEFTOVERS=${leftovers.join(',')}');
  dir.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>['SENTINEL=SENTINEL', 'LEFTOVERS=']);
    });

    // Mutation survivor 1458: a corrupt line that is not the last one reports
    // its own 1-based line number, never an off-by-two one.
    test('a corrupt middle line reports its own line number', () async {
      final run = await runDriver(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_corrupt_line_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  await File('${dir.path}/C.wal')
      .writeAsString('not json\n', mode: FileMode.append);
  await driver.put('C', 'k2', <String, Object?>{'v': 2});
  var lineNumber = -1;
  var tornTail = true;
  try {
    await FileWalRows(directoryPath: dir.path).rows('C');
  } on WalCorruption catch (error) {
    lineNumber = error.lineNumber;
    tornTail = error.tornTail;
  }
  stdout.writeln('LINE=$lineNumber');
  stdout.writeln('TORN=$tornTail');
  dir.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>['LINE=2', 'TORN=false']);
    });

    test('a stale staging file is swept, a fresh one is kept', () async {
      final run = await runDriver(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_sweep_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  final stale = File('${dir.path}/C.wal.999.1.tmp')..writeAsStringSync('STALE');
  stale.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 1)));
  final fresh = File('${dir.path}/C.wal.999.2.tmp')..writeAsStringSync('FRESH');
  await driver.compact('C');
  stdout.writeln('STALE=${stale.existsSync()}');
  stdout.writeln('FRESH=${fresh.existsSync()}');
  dir.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>['STALE=false', 'FRESH=true']);
    });

    // Mutation survivor 1460: `builtin.or_0` at
    // lib/src/self_host/persistence_file_wal_rows_methods.dart:431 flips the
    // staging filter from `!startsWith || !endsWith` to `&&`, which sweeps a
    // stale file matching only one of the two guards. Only a file that is
    // both `<segment>.`-prefixed and `.tmp`-suffixed may be deleted.
    test('a stale file matching only one staging guard is kept', () async {
      final run = await runDriver(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_sweep_guards_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  final old = DateTime.now().subtract(const Duration(days: 1));
  final stale = File('${dir.path}/C.wal.999.1.tmp')..writeAsStringSync('STALE');
  final prefixOnly = File('${dir.path}/C.wal.backup')
    ..writeAsStringSync('PREFIX');
  final suffixOnly = File('${dir.path}/other.tmp')
    ..writeAsStringSync('SUFFIX');
  stale.setLastModifiedSync(old);
  prefixOnly.setLastModifiedSync(old);
  suffixOnly.setLastModifiedSync(old);
  await driver.compact('C');
  stdout.writeln('STALE=${stale.existsSync()}');
  stdout.writeln('PREFIX=${prefixOnly.existsSync()}');
  stdout.writeln('SUFFIX=${suffixOnly.existsSync()}');
  dir.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>[
        'STALE=false',
        'PREFIX=true',
        'SUFFIX=true',
      ]);
    });

    test('a large segment folds while streaming', () async {
      final run = await runDriver(r'''
import 'dart:convert';
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_fold_');
  final buffer = StringBuffer();
  for (var i = 0; i < 200000; i++) {
    buffer.writeln(jsonEncode(<String, Object?>{
      'key': 'k${i % 100}',
      'row': <String, Object?>{'i': i},
    }));
  }
  buffer.writeln(jsonEncode(<String, Object?>{
    'key': 'k0',
    'row': <String, Object?>{'big': 'y' * 1000000},
  }));
  File('${dir.path}/C.wal').writeAsStringSync(buffer.toString());
  final rows = await FileWalRows(directoryPath: dir.path).rows('C');
  final big = rows.firstWhere((row) => row['big'] != null)['big']! as String;
  stdout.writeln('ROWS=${rows.length}');
  stdout.writeln('BIG=${big.length}');
  stdout.writeln('FIRST_BIG=${rows.first['big'] != null}');
  dir.deleteSync(recursive: true);
}
''');
      expect(linesOf(run), <String>[
        'ROWS=100',
        'BIG=1000000',
        'FIRST_BIG=true',
      ]);
      final source = CodeBuilderFactory.emit(factory.fileWalRows());
      expect(
        source,
        isNot(contains('readAsBytes')),
        reason: 'the fold must stream, never buffer the whole segment',
      );
      expect(source, contains('.openRead()'));
      expect(source, isNot(contains('LineSplitter().convert(')));
    });
  });

  /// Issue #2038: the emitted WAL driver must reject corrupt records instead
  /// of silently dropping keys, must not decode invalid UTF-8 leniently, must
  /// only flag a torn tail when the segment lacks a final newline, and must
  /// repair a valid newline-less tail instead of truncating it away. These
  /// drive the emitted driver, matching the acceptance criteria.
  Future<ProcessResult> runWalDriverScript(String script) async {
    final temp = await Directory.systemTemp.createTemp('zcg_wal_2038_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final rowsOp = const PersistenceFactory()
        .emit(coreVersion: '8.0.0-dev.3')
        .firstWhere((op) => op.path.endsWith('persistent_rows.dart'));
    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${lib.path}/persistent_rows.dart').writeAsStringSync(rowsOp.content!);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: l3_wal_proof\n'
      'environment:\n'
      '  sdk: ^3.0.0\n',
    );
    Directory('${temp.path}/bin').createSync();
    File('${temp.path}/bin/check.dart').writeAsStringSync(script);
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'run',
      'bin/check.dart',
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted driver exited ${run.exitCode}:\n'
          '${run.stderr}\n${run.stdout}',
    );
    return run;
  }

  List<String> walLinesOf(ProcessResult run) =>
      (run.stdout as String).trim().split('\n');

  group('the emitted fold rejects corrupt records (issue #2038)', () {
    test(
      'a record without key, or with a non-Map row, raises WalCorruption',
      () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final root = Directory.systemTemp.createTempSync('wal_schema_');
  final cases = <String, String>{
    'empty-object': '{}',
    'missing-key': '{"row":{"v":1}}',
    'row-number': '{"key":"k","row":123}',
    'row-string': '{"key":"k","row":"bad"}',
    'erased-false-row-number': '{"key":"k","erased":false,"row":123}',
  };
  for (final entry in cases.entries) {
    final dir = Directory('${root.path}/${entry.key}')
      ..createSync(recursive: true);
    File('${dir.path}/C.wal').writeAsStringSync('${entry.value}\n');
    var verdict = 'NO-THROW';
    try {
      await FileWalRows(directoryPath: dir.path).rows('C');
    } on WalCorruption {
      verdict = 'WAL_CORRUPTION';
    } on Object catch (error) {
      verdict = 'OTHER:${error.runtimeType}';
    }
    stdout.writeln('${entry.key}=$verdict');
    dir.deleteSync(recursive: true);
  }
  root.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'empty-object=WAL_CORRUPTION',
          'missing-key=WAL_CORRUPTION',
          'row-number=WAL_CORRUPTION',
          'row-string=WAL_CORRUPTION',
          'erased-false-row-number=WAL_CORRUPTION',
        ], reason: '${run.stdout}');
      },
    );

    test(
      'an explicit tombstone still erases and a live row still reads',
      () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_tomb_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  await driver.put('C', 'k2', <String, Object?>{'v': 2});
  // A valid tombstone written the way erase() writes it.
  await File('${dir.path}/C.wal').writeAsString(
    '{"key":"k1","erased":true}\n',
    mode: FileMode.append,
  );
  final rows = await driver.rows('C');
  stdout.writeln('COUNT=${rows.length}');
  stdout.writeln('HAS_K1=${rows.any((row) => row['v'] == 1)}');
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>['COUNT=1', 'HAS_K1=false']);
      },
    );

    test('invalid UTF-8 in a segment raises WalCorruption, not a replacement character', () async {
      final run = await runWalDriverScript(r'''
import 'dart:convert';
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_utf8_');
  final good = utf8.encode('{"key":"ok","row":{"v":1}}\n');
  final bad = <int>[
    ...utf8.encode('{"key":"bad","row":{"v":"a'),
    0xFF,
    ...utf8.encode('b"}}\n'),
  ];
  File('${dir.path}/C.wal').writeAsBytes([...good, ...bad]);
  var verdict = 'NO-THROW';
  try {
    await FileWalRows(directoryPath: dir.path).rows('C');
  } on WalCorruption {
    verdict = 'WAL_CORRUPTION';
  } on Object catch (error) {
    verdict = 'OTHER:${error.runtimeType}';
  }
  stdout.writeln('VERDICT=$verdict');
  dir.deleteSync(recursive: true);
}
''');
      expect(walLinesOf(run), <String>['VERDICT=WAL_CORRUPTION']);
    });

    test('a newline-terminated corrupt final line throws, a torn one recovers (issues #2038/#2225)', () async {
      final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  Future<Map<String, Object?>> runCase(String suffix) async {
    final dir = Directory.systemTemp.createTempSync('wal_torn_');
    File('${dir.path}/C.wal').writeAsStringSync(
      '{"key":"ok","row":{"v":1}}\nnot json$suffix',
    );
    final outcome = <String, Object?>{};
    try {
      final rows = await FileWalRows(directoryPath: dir.path).rows('C');
      outcome['VERDICT'] = 'RECOVERED';
      outcome['COUNT'] = rows.length;
      outcome['HAS_OK'] = rows.any((row) => row['v'] == 1);
    } on WalCorruption catch (error) {
      outcome['VERDICT'] = 'WAL_CORRUPTION';
      outcome['LINE'] = error.lineNumber;
      outcome['TORN'] = error.tornTail;
    }
    dir.deleteSync(recursive: true);
    return outcome;
  }

  final terminated = await runCase('\n');
  stdout.writeln(
    'TERMINATED=${terminated['VERDICT']}/line${terminated['LINE']}/torn${terminated['TORN']}',
  );
  final torn = await runCase('');
  stdout.writeln(
    'TORNONLY=${torn['VERDICT']}/count${torn['COUNT']}/ok${torn['HAS_OK']}',
  );
}
''');
      expect(walLinesOf(run), <String>[
        'TERMINATED=WAL_CORRUPTION/line2/tornfalse',
        'TORNONLY=RECOVERED/count1/oktrue',
      ], reason: '${run.stdout}');
    });
  });

  group(
    'the emitted append repairs a valid newline-less tail (issue #2038)',
    () {
      test('a valid newline-less JSON tail survives the next append as a repaired line', () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_tail_');
  final driver = FileWalRows(directoryPath: dir.path);
  // A complete record and a valid record with NO trailing newline: the
  // driver must repair the tail with '\n' instead of truncating it away.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"a","row":{"v":1}}\n{"key":"b","row":{"v":2}}',
  );
  await driver.put('C', 'c', <String, Object?>{'v': 3});
  final rows = await driver.rows('C');
  stdout.writeln('COUNT=${rows.length}');
  stdout.writeln('HAS_B=${rows.any((row) => row['v'] == 2)}');
  stdout.writeln(
    'ENDS_WITH_NEWLINE='
    '${File('${dir.path}/C.wal').readAsStringSync().endsWith('\n')}',
  );
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'COUNT=3',
          'HAS_B=true',
          'ENDS_WITH_NEWLINE=true',
        ], reason: '${run.stdout}');
      });

      test(
        'a genuinely corrupt tail is still truncated and the append succeeds',
        () async {
          final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_tail_bad_');
  final driver = FileWalRows(directoryPath: dir.path);
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"a","row":{"v":1}}\nnot json tail',
  );
  await driver.put('C', 'c', <String, Object?>{'v': 3});
  final rows = await driver.rows('C');
  stdout.writeln('COUNT=${rows.length}');
  stdout.writeln('HAS_A=${rows.any((row) => row['v'] == 1)}');
  dir.deleteSync(recursive: true);
}
''');
          expect(walLinesOf(run), <String>[
            'COUNT=2',
            'HAS_A=true',
          ], reason: '${run.stdout}');
        },
      );
    },
  );

  group(
    'the emitted driver canonicalizes composite Map slot keys (issue #2286)',
    () {
      test(
        'put with one key order erases with a different order, zero live rows',
        () async {
          final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_canon_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', {'a': 1, 'b': 2}, <String, Object?>{'v': 1});
  final erased = await driver.erase('C', {'b': 2, 'a': 1});
  final rows = await driver.rows('C');
  stdout.writeln('ERASED=$erased');
  stdout.writeln('COUNT=${rows.length}');
  dir.deleteSync(recursive: true);
}
''');
          expect(walLinesOf(run), <String>[
            'ERASED=true',
            'COUNT=0',
          ], reason: 'reordered composite keys must address the same slot');
        },
      );

      test('a nested Map key with reordered inner keys still erases', () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_canon_nested_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', {'a': {'b': 1, 'c': 2}, 'd': 3}, <String, Object?>{'v': 1});
  final erased = await driver.erase('C', {'d': 3, 'a': {'c': 2, 'b': 1}});
  final rows = await driver.rows('C');
  stdout.writeln('ERASED=$erased');
  stdout.writeln('COUNT=${rows.length}');
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'ERASED=true',
          'COUNT=0',
        ], reason: 'nested Map keys canonicalize recursively');
      });

      test('a corrupt line newer than the key raises WalCorruption instead of returning false', () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_livecorrupt_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  // A corrupt line NEWER than k1's record: _isLive must surface
  // WalCorruption instead of silently skipping it and erasing.
  File('${dir.path}/C.wal').writeAsStringSync('not json\n', mode: FileMode.append);
  var verdict = 'NO-THROW';
  try {
    await driver.erase('C', 'k1');
  } on WalCorruption {
    verdict = 'WAL_CORRUPTION';
  } on Object catch (error) {
    verdict = 'OTHER:${error.runtimeType}';
  }
  stdout.writeln('VERDICT=$verdict');
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'VERDICT=WAL_CORRUPTION',
        ], reason: '_isLive must report corruption like _fold does');
      });

      test('an invalid-UTF-8 line is skipped leniently while a valid-UTF-8 corrupt line throws', () async {
        final run = await runWalDriverScript(r'''
import 'dart:convert';
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  // Invalid-UTF-8 (torn/prefix byte artifact) newer than the key: skipped
  // leniently, so erasing the older key still answers bool (#192/#418).
  final dir = Directory.systemTemp.createTempSync('wal_live_utf8_');
  final driver = FileWalRows(directoryPath: dir.path);
  await driver.put('C', 'k1', <String, Object?>{'v': 1});
  await File('${dir.path}/C.wal')
      .writeAsBytes(<int>[0xFF, 0xFE, 0x0A], mode: FileMode.append);
  var older = '';
  try {
    older = '${await driver.erase('C', 'k1')}';
  } on Object catch (error) {
    older = 'error:${error.runtimeType}';
  }
  stdout.writeln('OLDER=$older');
  // Valid-UTF-8 corrupt line newer than the key: throws WalCorruption (#2286c).
  final dir2 = Directory.systemTemp.createTempSync('wal_live_utf8b_');
  final driver2 = FileWalRows(directoryPath: dir2.path);
  await driver2.put('C', 'k2', <String, Object?>{'v': 2});
  File('${dir2.path}/C.wal').writeAsStringSync('not json\n', mode: FileMode.append);
  var verdict = 'NO-THROW';
  try {
    await driver2.erase('C', 'k2');
  } on WalCorruption {
    verdict = 'WAL_CORRUPTION';
  } on Object catch (error) {
    verdict = 'OTHER:${error.runtimeType}';
  }
  stdout.writeln('VALID_CORRUPT=$verdict');
  dir.deleteSync(recursive: true);
  dir2.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'OLDER=true',
          'VALID_CORRUPT=WAL_CORRUPTION',
        ], reason: 'invalid-UTF-8 skipped, valid-UTF-8 corruption throws');
      });
    },
  );

  group(
    'the emitted fold buckets a reordered composite Map key by canonical slot',
    () {
      test(
        'writing a reordered composite Map overwrites the same row',
        () async {
          final run = await runWalDriverScript(r'''
import 'dart:io';
import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_reordered_map_');
  final driver = FileWalRows(directoryPath: dir.path);
  // Same composite key, two insertion orders: the fold must bucket both to
  // one row, the last write winning — not two rows under order-sensitive
  // jsonEncode slots (issue #2186).
  await driver.put('C', {'a': 1, 'b': 2}, <String, Object?>{'v': 1});
  await driver.put('C', {'b': 2, 'a': 1}, <String, Object?>{'v': 2});
  final rows = await driver.rows('C');
  stdout.writeln('ROWS=${rows.length}');
  stdout.writeln('V=${rows.first['v']}');
  dir.deleteSync(recursive: true);
}
''');
          expect(
            walLinesOf(run),
            <String>['ROWS=1', 'V=2'],
            reason:
                'a reordered composite Map key must fold to the same row: '
                '${run.stdout}',
          );
        },
      );
    },
  );

  /// Issue #2225: `_fold` must truncate/recover a crash-torn final line
  /// instead of throwing `WalCorruption` (which bricked `adapter.load()` and
  /// `ZuraffaBootstrap.run()` after a crash mid-append), while still throwing
  /// for non-final corrupt lines and complete lines missing `'key'`.
  group('the emitted fold recovers a crash-torn final line (issue #2225)', () {
    test('a torn corrupt final line is truncated and the load succeeds (issue #2225)', () async {
      final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_torn_recover_');
  // A complete valid record followed by a crash-torn, incomplete JSON line
  // with no trailing newline: a crash mid-append must not brick the load.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"ok","row":{"v":1}}\n{"key":"half","ro',
  );
  final rows = await FileWalRows(directoryPath: dir.path).rows('C');
  stdout.writeln('COUNT=${rows.length}');
  stdout.writeln('HAS_OK=${rows.any((row) => row['v'] == 1)}');
  stdout.writeln(
    'TAIL_CLEAN='
    '${!File('${dir.path}/C.wal').readAsStringSync().contains('half')}',
  );
  dir.deleteSync(recursive: true);
}
''');
      expect(walLinesOf(run), <String>[
        'COUNT=1',
        'HAS_OK=true',
        'TAIL_CLEAN=true',
      ], reason: '${run.stdout}');
    });

    test(
      'a corrupt non-final line still throws WalCorruption (issue #2225)',
      () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_nonfinal_');
  // The corrupt line is not the final one: it must still raise.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"ok","row":{"v":1}}\nnot json\n{"key":"ok2","row":{"v":2}}\n',
  );
  var verdict = 'NO-THROW';
  try {
    await FileWalRows(directoryPath: dir.path).rows('C');
  } on WalCorruption {
    verdict = 'WAL_CORRUPTION';
  }
  stdout.writeln('VERDICT=$verdict');
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>['VERDICT=WAL_CORRUPTION']);
      },
    );

    test('a complete final line missing key still throws WalCorruption (issue #2225)', () async {
      final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_missingkey_');
  // Newline-terminated (complete) final line with no 'key': must still throw.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"ok","row":{"v":1}}\n{"row":{"v":2}}\n',
  );
  var verdict = 'NO-THROW';
  try {
    await FileWalRows(directoryPath: dir.path).rows('C');
  } on WalCorruption {
    verdict = 'WAL_CORRUPTION';
  }
  stdout.writeln('VERDICT=$verdict');
  dir.deleteSync(recursive: true);
}
''');
      expect(walLinesOf(run), <String>['VERDICT=WAL_CORRUPTION']);
    });
  });

  /// The review finding on PR #2698: the emitted `_walkBackwards` reader's
  /// CRLF tolerance — the trailing-CR strip and the blank-line skip in
  /// `lib/src/self_host/persistence_file_wal_rows_segments.dart` — had no test
  /// that fails without it (the suite only ever wrote LF-only segments, so
  /// removing either line still passed everything). The blank CRLF line is
  /// only reachable through `_walkBackwards`, whose sole public caller is
  /// `erase` (`erase` -> `_isLive` -> `_walkBackwards`); `rows` reads through
  /// the fold, so the erase test below is the one that fails without the lines.
  group(
    'the emitted reader tolerates CRLF line endings (PR #2698 finding)',
    () {
      test(
        'erasing from a CRLF segment with a trailing blank line tolerates it',
        () async {
          final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_crlf_erase_');
  // CRLF segment whose final line is blank: erase() -> _isLive ->
  // _walkBackwards must skip the blank CRLF line instead of raising
  // WalCorruption. Without the trailing-CR strip / empty skip the "\r" line
  // is corrupt, so this fails when the CRLF lines are removed.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"k1","row":{"v":1}}\r\n'
    '\r\n',
  );
  final erased = await FileWalRows(directoryPath: dir.path).erase('C', 'k1');
  stdout.writeln('ERASED=$erased');
  final rows = await FileWalRows(directoryPath: dir.path).rows('C');
  stdout.writeln('COUNT=${rows.length}');
  dir.deleteSync(recursive: true);
}
''');
          expect(walLinesOf(run), <String>[
            'ERASED=true',
            'COUNT=0',
          ], reason: '${run.stdout}');
        },
      );

      test('a CRLF segment with a blank line loads via rows and skips the blank line', () async {
        final run = await runWalDriverScript(r'''
import 'dart:io';

import 'package:l3_wal_proof/persistent_rows.dart';

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync('wal_crlf_rows_');
  // Read path (the fold): a CRLF segment with a blank line must load the
  // records and skip the blank line rather than raise WalCorruption.
  File('${dir.path}/C.wal').writeAsStringSync(
    '{"key":"a","row":{"v":1}}\r\n'
    '\r\n'
    '{"key":"b","row":{"v":2}}\r\n',
  );
  final rows = await FileWalRows(directoryPath: dir.path).rows('C');
  stdout.writeln('COUNT=${rows.length}');
  stdout.writeln('HAS_A=${rows.any((row) => row['v'] == 1)}');
  stdout.writeln('HAS_B=${rows.any((row) => row['v'] == 2)}');
  dir.deleteSync(recursive: true);
}
''');
        expect(walLinesOf(run), <String>[
          'COUNT=2',
          'HAS_A=true',
          'HAS_B=true',
        ], reason: '${run.stdout}');
      });
    },
  );
}
