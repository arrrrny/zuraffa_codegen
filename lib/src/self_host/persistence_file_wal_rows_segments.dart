part of 'persistence_file_wal_rows_emitters.dart';

extension PersistenceFileWalRowsSegments on PersistenceFactoryTarget {
  List<Method> fileWalRowsSegmentMethods() => [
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
          'if (!await segment.exists()) return false;\n'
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
        ..docs.add(
          '/// The segment file [collection] appends to.\n'
          '///\n'
          '/// A collection is one plain file-name segment: the empty '
          'name, `.`, `..`, a path separator or a NUL is rejected before '
          'the filesystem is touched, and the resolved path must stay '
          'under [directoryPath].',
        )
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'collection'
              ..type = refer('String'),
          ),
        )
        ..body = Code(
          'if (collection.isEmpty ||\n'
          "    collection == '.' ||\n"
          "    collection == '..' ||\n"
          "    collection.contains('/') ||\n"
          "    collection.contains(r'\\') ||\n"
          "    collection.contains('\\u0000')) {\n"
          '  throw ArgumentError.value(\n'
          '    collection,\n'
          "    'collection',\n"
          "    'must be one plain file-name segment',\n"
          '  );\n'
          '}\n'
          'final root = Directory(directoryPath).absolute.uri.normalizePath();\n'
          'final segment = root\n'
          "    .resolve('\${Uri.encodeComponent(collection)}.wal')\n"
          '    .normalizePath();\n'
          'final remainder = segment.path.startsWith(root.path)\n'
          '    ? segment.path.substring(root.path.length)\n'
          "    : '';\n"
          "if (remainder.isEmpty || remainder.contains('/')) {\n"
          '  throw ArgumentError.value(\n'
          '    collection,\n'
          "    'collection',\n"
          "    'escapes directoryPath',\n"
          '  );\n'
          '}\n'
          'return File.fromUri(segment);',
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
