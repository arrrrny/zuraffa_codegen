/// The `FileWalRows` driver emitter (split out of `PersistenceFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';

extension PersistenceFileWalRowsEmitters on PersistenceFactory {
  /// The real `dart:io` rows driver: one append-only segment per collection,
  /// one JSON record per line, last record wins, `erased` records are
  /// tombstones, a torn tail is reported as [WalCorruption] (and repaired by
  /// the next write), and a segment that outgrows its threshold compacts back
  /// to its live rows.
  Class fileWalRows() => Class(
    (b) => b
      ..name = 'FileWalRows'
      ..modifier = ClassModifier.final$
      ..implements.add(refer('PersistentStoreRows'))
      ..docs.add(
        '/// An append-only, `dart:io`-backed [PersistentStoreRows].\n'
        '///\n'
        '/// Each collection lives in its own `<collection>.wal` segment under '
        '[directoryPath]; every write appends one JSON record, so a replay is '
        'the fold of that log — last record per key wins, an `erased` record '
        'removes the key. The directory is created on the first write.\n'
        '///\n'
        '/// The key is persisted as its JSON value, not as text: `1` and '
        "`'1'` are distinct principal keys to [ZfaStore], so flattening them "
        'through `toString()` would silently collapse two rows into one. A key '
        '`jsonEncode` cannot represent is rejected by the write rather than '
        'flattened.\n'
        '///\n'
        '/// The log is append-only between compactions: a segment grows with '
        'the number of writes, not the number of live rows, so [rows] '
        'compacts it automatically once it outgrows [_compactThresholdBytes] '
        'and carries dead records, and [compact] forces the same rewrite.',
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'directoryPath'
            ..modifier = FieldModifier.final$
            ..type = refer('String'),
        ),
        Field(
          (f) => f
            ..name = '_compactThresholdBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('64 * 1024'),
        ),
        Field(
          (f) => f
            ..name = '_chunkBytes'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('int')
            ..assignment = Code('4096'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'directoryPath'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'rows'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<List<Map<String, Object?>>>')
            ..modifier = MethodModifier.async
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'return List<Map<String, Object?>>.unmodifiable(\n'
              '  (await _replay(collection)).values,\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'put'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
              Parameter(
                (p) => p
                  ..name = 'row'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = Code(
              'await _append(collection, <String, Object?>{\n'
              '  \'key\': key,\n'
              '  \'row\': row,\n'
              '});',
            ),
        ),
        Method(
          (m) => m
            ..name = 'erase'
            ..annotations.add(refer('override'))
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..type = refer('Object'),
              ),
            ])
            ..body = Code(
              'if (!await _isLive(collection, jsonEncode(key))) return false;\n'
              'await _append(collection, <String, Object?>{\n'
              '  \'key\': key,\n'
              '  \'erased\': true,\n'
              '});\n'
              'return true;',
            ),
        ),
        Method(
          (m) => m
            ..name = '_replay'
            ..returns = refer('Future<Map<String, Map<String, Object?>>>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// The live rows of the collection\'s segment, compacting the '
              'segment first when it has outgrown its threshold and carries '
              'dead records.\n'
              '///\n'
              '/// The compaction is a best-effort side effect of this read: '
              'it is skipped when the segment cannot be written (a read-only '
              'directory, a failed swap), because the folded rows are valid '
              'either way. It is not a substitute for the caller\'s locking '
              'when several writers share one segment.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final (latest, records) = await _fold(collection);\n'
              'final segment = _segment(collection);\n'
              'if (records > latest.length &&\n'
              '    segment.existsSync() &&\n'
              '    segment.lengthSync() > _compactThresholdBytes) {\n'
              '  try {\n'
              '    await _writeLatest(segment, latest);\n'
              '  } on FileSystemException {\n'
              '    // Compaction is best-effort: the folded rows are still\n'
              '    // valid, and a read must not fail because the segment is\n'
              '    // not writable.\n'
              '  }\n'
              '}\n'
              'return <String, Map<String, Object?>>{\n'
              '  for (final entry in latest.entries)\n'
              '    entry.key: <String, Object?>{\n'
              '      for (final field in (entry.value[\'row\']! as Map).entries)\n'
              '        \'\${field.key}\': field.value,\n'
              '    },\n'
              '};',
            ),
        ),
        Method(
          (m) => m
            ..name = '_append'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Appends one durable record to the segment.\n'
              '///\n'
              '/// A crash-torn tail is dropped first: the segment is '
              'truncated back to its last complete record, so the repaired '
              'log replays cleanly.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'record'
                  ..type = refer('Map<String, Object?>'),
              ),
            ])
            ..body = Code(
              'await Directory(directoryPath).create(recursive: true);\n'
              'final segment = _segment(collection);\n'
              'if (segment.existsSync() && segment.lengthSync() > 0) {\n'
              '  final complete = await _completeLength(segment);\n'
              '  if (complete < segment.lengthSync()) {\n'
              '    final repaired = await segment.open(mode: FileMode.append);\n'
              '    try {\n'
              '      await repaired.truncate(complete);\n'
              '    } finally {\n'
              '      await repaired.close();\n'
              '    }\n'
              '  }\n'
              '}\n'
              'await segment.writeAsString(\n'
              '  \'\${jsonEncode(record)}\\n\',\n'
              '  mode: FileMode.append,\n'
              '  flush: true,\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'compact'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Rewrites [collection]\'s segment as the live rows alone: '
              'one record per key, tombstones dropped, and the segment '
              'swapped atomically through a scratch file and a rename.\n'
              '///\n'
              '/// [rows] compacts automatically once a segment outgrows its '
              'threshold and carries dead records; call this to force the '
              'rewrite.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return;\n'
              'final (latest, _) = await _fold(collection);\n'
              'await _writeLatest(segment, latest);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_fold'
            ..returns = refer(
              'Future<(Map<String, Map<String, Object?>>, int)>',
            )
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Folds the collection\'s segment into its live records, '
              'with the number of records read.\n'
              '///\n'
              '/// The segment is decoded leniently, so bytes that are not '
              'valid UTF-8 reach the same fold as any other bad line instead '
              'of throwing a decode error past it. A line that is not a '
              'decodable record raises [WalCorruption] carrying its line '
              'number; the segment\'s last line is flagged as a torn tail '
              'instead of being skipped.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final latest = <String, Map<String, Object?>>{};\n'
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return (latest, 0);\n'
              'final lines = const LineSplitter().convert(\n'
              '  utf8.decode(await segment.readAsBytes(), allowMalformed: true),\n'
              ');\n'
              'var records = 0;\n'
              'for (var index = 0; index < lines.length; index++) {\n'
              '  final line = lines[index];\n'
              '  if (line.isEmpty) continue;\n'
              '  records++;\n'
              '  final Object? record;\n'
              '  try {\n'
              '    record = jsonDecode(line);\n'
              '  } on FormatException {\n'
              '    throw WalCorruption(\n'
              '      collection: collection,\n'
              '      lineNumber: index + 1,\n'
              '      line: line,\n'
              '      tornTail: index == lines.length - 1,\n'
              '    );\n'
              '  }\n'
              '  if (record is! Map) {\n'
              '    throw WalCorruption(\n'
              '      collection: collection,\n'
              '      lineNumber: index + 1,\n'
              '      line: line,\n'
              '      tornTail: index == lines.length - 1,\n'
              '    );\n'
              '  }\n'
              '  final slot = jsonEncode(record[\'key\']);\n'
              '  if (record[\'row\'] is Map) {\n'
              '    latest[slot] = <String, Object?>{\n'
              '      for (final entry in record.entries)\n'
              '        \'\${entry.key}\': entry.value,\n'
              '    };\n'
              '  } else {\n'
              '    latest.remove(slot);\n'
              '  }\n'
              '}\n'
              'return (latest, records);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_writeLatest'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Rewrites [segment] as [latest] alone, swapped in atomically '
              'through a scratch file and a rename.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
              Parameter(
                (p) => p
                  ..name = 'latest'
                  ..type = refer('Map<String, Map<String, Object?>>'),
              ),
            ])
            ..body = Code(
              'final scratch = File(\'\${segment.path}.tmp\');\n'
              'await scratch.writeAsString(\n'
              '  latest.isEmpty\n'
              '      ? \'\'\n'
              '      : \'\${latest.values.map((record) => jsonEncode(record)).join(\'\\n\')}\\n\',\n'
              '  flush: true,\n'
              ');\n'
              'await scratch.rename(segment.path);',
            ),
        ),
        Method(
          (m) => m
            ..name = '_completeLength'
            ..returns = refer('Future<int>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// The byte length of [segment] up to and including its last '
              'newline: the end of its last complete record, or zero when it '
              'has no newline at all.',
            )
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
            )
            ..body = Code(
              'final reader = await segment.open();\n'
              'try {\n'
              '  var end = await reader.length();\n'
              '  while (end > 0) {\n'
              '    final start = end > _chunkBytes ? end - _chunkBytes : 0;\n'
              '    await reader.setPosition(start);\n'
              '    final chunk = await reader.read(end - start);\n'
              '    for (var index = chunk.length - 1; index >= 0; index--) {\n'
              '      if (chunk[index] == 0x0A) return start + index + 1;\n'
              '    }\n'
              '    end = start;\n'
              '  }\n'
              '  return 0;\n'
              '} finally {\n'
              '  await reader.close();\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = '_isLive'
            ..returns = refer('Future<bool>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Whether [slot]\'s newest record is a live row.\n'
              '///\n'
              '/// The segment is walked backwards from its tail and the walk '
              'stops at the key\'s newest record, so erasing a key that was '
              'just written reads one record, not the whole segment. A line '
              'that does not decode is skipped rather than thrown, so this '
              'answers a bool even on a corrupt segment.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'slot'
                  ..type = refer('String'),
              ),
            ])
            ..body = Code(
              'final segment = _segment(collection);\n'
              'if (!segment.existsSync()) return false;\n'
              'var live = false;\n'
              'await _walkBackwards(segment, (line) {\n'
              '  final Object? record;\n'
              '  try {\n'
              '    record = jsonDecode(line);\n'
              '  } on FormatException {\n'
              '    return false;\n'
              '  }\n'
              '  if (record is! Map || jsonEncode(record[\'key\']) != slot) {\n'
              '    return false;\n'
              '  }\n'
              '  live = record[\'row\'] is Map;\n'
              '  return true;\n'
              '});\n'
              'return live;',
            ),
        ),
        Method(
          (m) => m
            ..name = '_walkBackwards'
            ..returns = refer('Future<void>')
            ..modifier = MethodModifier.async
            ..docs.add(
              '/// Calls [visit] on [segment]\'s lines from the last to the '
              'first, stopping as soon as it returns true.\n'
              '///\n'
              '/// A line is decoded leniently: bytes that are not valid UTF-8 '
              'become replacement characters instead of throwing, so the '
              'visitor decides what to do with an undecodable line.',
            )
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'segment'
                  ..type = refer('File'),
              ),
              Parameter(
                (p) => p
                  ..name = 'visit'
                  ..type = refer('bool Function(String line)'),
              ),
            ])
            ..body = Code(
              'final reader = await segment.open();\n'
              'try {\n'
              '  var end = await reader.length();\n'
              '  final pending = <int>[];\n'
              '  while (end > 0) {\n'
              '    final start = end > _chunkBytes ? end - _chunkBytes : 0;\n'
              '    await reader.setPosition(start);\n'
              '    final chunk = await reader.read(end - start);\n'
              '    for (var index = chunk.length - 1; index >= 0; index--) {\n'
              '      if (chunk[index] != 0x0A) {\n'
              '        pending.add(chunk[index]);\n'
              '        continue;\n'
              '      }\n'
              '      if (pending.isEmpty) continue;\n'
              '      if (visit(\n'
              '        utf8.decode(pending.reversed.toList(), allowMalformed: true),\n'
              '      )) {\n'
              '        return;\n'
              '      }\n'
              '      pending.clear();\n'
              '    }\n'
              '    end = start;\n'
              '  }\n'
              '  if (pending.isNotEmpty) {\n'
              '    visit(utf8.decode(\n'
              '      pending.reversed.toList(),\n'
              '      allowMalformed: true,\n'
              '    ));\n'
              '  }\n'
              '} finally {\n'
              '  await reader.close();\n'
              '}',
            ),
        ),
        Method(
          (m) => m
            ..name = '_segment'
            ..returns = refer('File')
            ..docs.add('/// The segment file [collection] appends to.')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'collection'
                  ..type = refer('String'),
              ),
            )
            ..body = Code('return File(\'\$directoryPath/\$collection.wal\');'),
        ),
      ]),
  );
}
