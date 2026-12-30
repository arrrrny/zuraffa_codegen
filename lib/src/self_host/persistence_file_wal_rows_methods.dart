part of 'persistence_file_wal_rows_emitters.dart';

extension PersistenceFileWalRowsMethods on PersistenceFactory {
  List<Method> fileWalRowsMethods() => [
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
          'return _serialized(collection, () async {\n'
          '  return List<Map<String, Object?>>.unmodifiable(\n'
          '    (await _replay(collection)).values,\n'
          '  );\n'
          '});',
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
          'return _serialized(collection, () => _append(collection, '
          '<String, Object?>{\n'
          "  'key': key,\n"
          "  'row': row,\n"
          '}));',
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
          'return _serialized(collection, () async {\n'
          '  if (!await _isLive(collection, jsonEncode(key))) return false;\n'
          '  await _append(collection, <String, Object?>{\n'
          "    'key': key,\n"
          "    'erased': true,\n"
          '  });\n'
          '  return true;\n'
          '});',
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
          'either way. It runs serialized with the other operations of '
          'this driver in the same isolate; a writer in another process '
          'still needs its own coordination.',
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
          '    await segment.exists() &&\n'
          '    await segment.length() > _compactThresholdBytes) {\n'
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
          '/// A tail that is a complete record missing only its final newline is '
          'repaired by appending a newline; a genuinely corrupt or incomplete tail '
          'is truncated back to the last complete record, so the log replays cleanly.',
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
          'final segment = _segment(collection);\n'
          'await Directory(directoryPath).create(recursive: true);\n'
          'if (await segment.exists()) {\n'
          '  final length = await segment.length();\n'
          '  if (length > 0) {\n'
          '    final complete = await _completeLength(segment);\n'
          '    if (complete < length) {\n'
          '      Object? tailRecord;\n'
          '      try {\n'
          '        final reader = await segment.open();\n'
          '        try {\n'
          '          await reader.setPosition(complete);\n'
          '          final tailBytes = await reader.read(length - complete);\n'
          '          tailRecord = jsonDecode(utf8.decode(tailBytes, allowMalformed: false));\n'
          '        } finally {\n'
          '          await reader.close();\n'
          '        }\n'
          '      } on FormatException {\n'
          '        tailRecord = null;\n'
          '      }\n'
          '      final tailValid = tailRecord is Map\n'
          "          && tailRecord.containsKey('key')\n"
          "          && (tailRecord['row'] is Map\n"
          "              || (tailRecord['erased'] == true\n"
          "                  && !tailRecord.containsKey('row')));\n"
          '      if (tailValid) {\n'
          "        await segment.writeAsString('\\n', mode: FileMode.append, flush: true);\n"
          '      } else {\n'
          '        final repaired = await segment.open(mode: FileMode.append);\n'
          '        try {\n'
          '          await repaired.truncate(complete);\n'
          '        } finally {\n'
          '          await repaired.close();\n'
          '        }\n'
          '      }\n'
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
          'return _serialized(collection, () async {\n'
          '  final segment = _segment(collection);\n'
          '  if (!await segment.exists()) return;\n'
          '  final (latest, _) = await _fold(collection);\n'
          '  await _writeLatest(segment, latest);\n'
          '});',
        ),
    ),
    Method(
      (m) => m
        ..name = '_serialized'
        ..types.add(refer('T'))
        ..returns = refer('Future<T>')
        ..modifier = MethodModifier.async
        ..docs.add(
          '/// Runs [action] after every earlier operation on the same '
          'segment finished.\n'
          '///\n'
          '/// The chain is per collection segment and lives in this '
          'isolate, so an append, an erase, a fold and the compaction of a '
          'fold never interleave here. Writers in other processes are '
          'outside the chain.',
        )
        ..requiredParameters.addAll([
          Parameter(
            (p) => p
              ..name = 'collection'
              ..type = refer('String'),
          ),
          Parameter(
            (p) => p
              ..name = 'action'
              ..type = refer('Future<T> Function()'),
          ),
        ])
        ..body = Code(
          'final key = _segment(collection).absolute.path;\n'
          'final previous = _tails[key] ?? Future<void>.value();\n'
          'final turn = Completer<void>();\n'
          '_tails[key] = turn.future;\n'
          'try {\n'
          '  await previous;\n'
          '  final result = await action();\n'
          '  return result;\n'
          '} finally {\n'
          '  turn.complete();\n'
          '  _tails.removeWhere(\n'
          '    (tailKey, tail) => tailKey == key && identical(tail, turn.future),\n'
          '  );\n'
          '}',
        ),
    ),
    Method(
      (m) => m
        ..name = '_fold'
        ..returns = refer('Future<(Map<String, Map<String, Object?>>, int)>')
        ..modifier = MethodModifier.async
        ..docs.add(
          '/// Folds the collection\'s segment into its live records, '
          'with the number of records read.\n'
          '///\n'
          '/// The segment is decoded strictly: bytes that are not valid '
          'UTF-8 raise [WalCorruption] instead of becoming replacement '
          'characters. A line that is not a decodable record — or a record '
          "without a 'key', or one whose 'row' is neither a map nor an "
          'explicit tombstone — raises [WalCorruption] carrying its line '
          'number; the final line is flagged as a torn tail only when the '
          'segment does not end with a newline.',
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
          'if (!await segment.exists()) return (latest, 0);\n'
          'var records = 0;\n'
          'var lineNumber = 0;\n'
          'String? pending;\n'
          'bool endsWithNewline = false;\n'
          '{\n'
          '  final size = await segment.length();\n'
          '  if (size > 0) {\n'
          '    final reader = await segment.open();\n'
          '    try {\n'
          '      await reader.setPosition(size - 1);\n'
          '      final last = await reader.read(1);\n'
          '      endsWithNewline = last.isNotEmpty && last.first == 0x0A;\n'
          '    } finally {\n'
          '      await reader.close();\n'
          '    }\n'
          '  }\n'
          '}\n'
          'void fold(String line, int number, bool tornTail) {\n'
          '  if (line.isEmpty) return;\n'
          '  records++;\n'
          '  final Object? record;\n'
          '  try {\n'
          '    record = jsonDecode(line);\n'
          '  } on FormatException {\n'
          '    throw WalCorruption(\n'
          '      collection: collection,\n'
          '      lineNumber: number,\n'
          '      line: line,\n'
          '      tornTail: tornTail,\n'
          '    );\n'
          '  }\n'
          '  if (record is! Map) {\n'
          '    throw WalCorruption(\n'
          '      collection: collection,\n'
          '      lineNumber: number,\n'
          '      line: line,\n'
          '      tornTail: tornTail,\n'
          '    );\n'
          '  }\n'
          "  if (!record.containsKey('key')) {\n"
          '    throw WalCorruption(\n'
          '      collection: collection,\n'
          '      lineNumber: number,\n'
          '      line: line,\n'
          '      tornTail: tornTail,\n'
          '    );\n'
          '  }\n'
          "  final row = record['row'];\n"
          '  if (row is Map) {\n'
          "    latest[jsonEncode(record['key'])] = <String, Object?>{\n"
          '      for (final entry in record.entries)\n'
          "        '\${entry.key}': entry.value,\n"
          '    };\n'
          "  } else if (record['erased'] == true && !record.containsKey('row')) {\n"
          '    latest.remove(jsonEncode(record[\'key\']));\n'
          '  } else {\n'
          '    throw WalCorruption(\n'
          '      collection: collection,\n'
          '      lineNumber: number,\n'
          '      line: line,\n'
          '      tornTail: tornTail,\n'
          '    );\n'
          '  }\n'
          '}\n'
          'final lines = segment\n'
          '    .openRead()\n'
          '    .transform(const Utf8Decoder(allowMalformed: false))\n'
          '    .transform(const LineSplitter());\n'
          'try {\n'
          '  await for (final line in lines) {\n'
          '    lineNumber++;\n'
          '    final previous = pending;\n'
          '    if (previous != null) fold(previous, lineNumber - 1, false);\n'
          '    pending = line;\n'
          '  }\n'
          '} on FormatException {\n'
          '  throw WalCorruption(\n'
          '    collection: collection,\n'
          '    lineNumber: lineNumber + 1,\n'
          "    line: '',\n"
          '    tornTail: false,\n'
          '  );\n'
          '}\n'
          'final tail = pending;\n'
          'if (tail != null) fold(tail, lineNumber, !endsWithNewline);\n'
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
          'through a scratch file and a rename.\n'
          '///\n'
          '/// The scratch name is unique to this isolate and call, so two '
          'compactions of one segment never share it, and it is removed '
          'when the swap fails. A scratch file a crashed compaction left '
          'behind is swept before the next one writes.',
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
          'await _sweepStaleStaging(segment);\n'
          'final scratch = File(\n'
          '  \'\${segment.path}.\$pid.\${_stagingSequence++}.tmp\',\n'
          ');\n'
          'try {\n'
          '  await scratch.writeAsString(\n'
          '    latest.isEmpty\n'
          '        ? \'\'\n'
          '        : \'\${latest.values.map((record) => jsonEncode(record)).join(\'\\n\')}\\n\',\n'
          '    flush: true,\n'
          '  );\n'
          '  await scratch.rename(segment.path);\n'
          '} on Object {\n'
          '  try {\n'
          '    if (await scratch.exists()) await scratch.delete();\n'
          '  } on FileSystemException {\n'
          '    // The failed swap is the error worth reporting.\n'
          '  }\n'
          '  rethrow;\n'
          '}',
        ),
    ),
    Method(
      (m) => m
        ..name = '_seedStagingSequence'
        ..static = true
        ..returns = refer('int')
        ..docs.add(
          '/// A random starting point for [_stagingSequence].\n'
          '///\n'
          '/// Isolates of one process share [pid], and a wall-clock seed '
          'lets two\n'
          '/// of them reach the same staging name, so each isolate starts '
          'at a\n'
          '/// random point of the sequence instead.',
        )
        ..body = Code(
          'final random = Random();\n'
          'return random.nextInt(1 << 30) * (1 << 30) +\n'
          '    random.nextInt(1 << 30);',
        ),
    ),
    Method(
      (m) => m
        ..name = '_sweepStaleStaging'
        ..static = true
        ..modifier = MethodModifier.async
        ..returns = refer('Future<void>')
        ..docs.add(
          '/// Deletes the staging files of [segment] a crashed compaction '
          'left behind.\n'
          '///\n'
          '/// A staging name is unique per compaction, so no later swap '
          'reuses it\n'
          '/// and debris would accumulate one file per crash. A staging '
          'file\n'
          '/// older than an hour cannot belong to a live compaction, so it '
          'is\n'
          '/// removed best-effort; a fresh one is never touched.',
        )
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'segment'
              ..type = refer('File'),
          ),
        )
        ..body = Code(
          'final cutoff = DateTime.now().subtract(const Duration(hours: 1));\n'
          'try {\n'
          '  await for (final entity in segment.parent.list()) {\n'
          '    if (entity is! File) continue;\n'
          '    if (!entity.path.startsWith(\'\${segment.path}.\') ||\n'
          '        !entity.path.endsWith(\'.tmp\')) {\n'
          '      continue;\n'
          '    }\n'
          '    try {\n'
          '      if ((await entity.stat()).modified.isBefore(cutoff)) {\n'
          '        await entity.delete();\n'
          '      }\n'
          '    } on FileSystemException {\n'
          '      // Best-effort: a staging file that cannot be removed is\n'
          '      // no worse than the debris it already is.\n'
          '    }\n'
          '  }\n'
          '} on FileSystemException {\n'
          '  // Best-effort: an unlistable directory keeps its debris.\n'
          '}',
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
  ];
}
