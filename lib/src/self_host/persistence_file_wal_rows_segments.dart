part of 'persistence_file_wal_rows_emitters.dart';

extension PersistenceFileWalRowsSegments on PersistenceFactory {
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
          'just written reads one record, not the whole segment. The slot '
          'is compared canonicalized, so a composite Map key matches '
          'regardless of insertion order. A line that is not valid UTF-8 '
          'is a torn or prefix byte artifact and is skipped (the #192/#418 '
          'erase leniency); a valid-UTF-8 line that does not decode, or a '
          'record with no \'key\' or a row that is neither a Map nor an '
          'explicit tombstone, raises [WalCorruption] instead of being '
          'skipped, matching [_fold].',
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
          'String? corruptLine;\n'
          'int? corruptOffset;\n'
          'await _walkBackwards(segment, (line, offset, validUtf8) {\n'
          '  if (!validUtf8) return false;\n'
          '  final Object? record;\n'
          '  try {\n'
          '    record = jsonDecode(line);\n'
          '  } on FormatException {\n'
          '    corruptLine = line;\n'
          '    corruptOffset = offset;\n'
          '    return true;\n'
          '  }\n'
          '  if (record is! Map) {\n'
          '    corruptLine = line;\n'
          '    corruptOffset = offset;\n'
          '    return true;\n'
          '  }\n'
          '  if (!record.containsKey(\'key\')) {\n'
          '    corruptLine = line;\n'
          '    corruptOffset = offset;\n'
          '    return true;\n'
          '  }\n'
          '  final row = record[\'row\'];\n'
          '  final tombstone = record[\'erased\'] == true\n'
          '      && !record.containsKey(\'row\');\n'
          '  if (row is! Map && !tombstone) {\n'
          '    corruptLine = line;\n'
          '    corruptOffset = offset;\n'
          '    return true;\n'
          '  }\n'
          '  if (_canonicalKeySlot(record[\'key\']) != slot) return false;\n'
          '  live = row is Map;\n'
          '  return true;\n'
          '});\n'
          'if (corruptLine != null) {\n'
          '  final prefix = await segment.open();\n'
          '  int lineNumber;\n'
          '  try {\n'
          '    final head = await prefix.read(corruptOffset!);\n'
          '    lineNumber = head.where((byte) => byte == 0x0A).length + 1;\n'
          '  } finally {\n'
          '    await prefix.close();\n'
          '  }\n'
          '  throw WalCorruption(\n'
          '    collection: collection,\n'
          '    lineNumber: lineNumber,\n'
          '    line: corruptLine!,\n'
          '    tornTail: false,\n'
          '  );\n'
          '}\n'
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
          'first, stopping as soon as it returns true, passing each line\'s '
          'start byte offset and whether it was valid UTF-8.\n'
          '///\n'
          '/// A line that is not valid UTF-8 is passed with '
          '`validUtf8: false` (decoded leniently) so the visitor can skip '
          'torn or prefix byte artifacts; valid-UTF-8 lines are decoded '
          'strictly and handed to the visitor for a real decision.',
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
              ..type = refer(
                'bool Function(String line, int lineOffset, bool validUtf8)',
              ),
          ),
        ])
        ..body = Code(
          'final reader = await segment.open();\n'
          'try {\n'
          '  var end = await reader.length();\n'
          '  final pending = <int>[];\n'
          '  var pendingLow = -1;\n'
          '  bool visitLine(List<int> bytes, int offset) {\n'
          '    String line;\n'
          '    bool validUtf8;\n'
          '    try {\n'
          '      line = utf8.decode(bytes.reversed.toList(),\n'
          '          allowMalformed: false);\n'
          '      validUtf8 = true;\n'
          '    } on FormatException {\n'
          '      line = utf8.decode(bytes.reversed.toList(),\n'
          '          allowMalformed: true);\n'
          '      validUtf8 = false;\n'
          '    }\n'
          '    return visit(line, offset, validUtf8);\n'
          '  }\n'
          '  while (end > 0) {\n'
          '    final start = end > _chunkBytes ? end - _chunkBytes : 0;\n'
          '    await reader.setPosition(start);\n'
          '    final chunk = await reader.read(end - start);\n'
          '    for (var index = chunk.length - 1; index >= 0; index--) {\n'
          '      if (chunk[index] != 0x0A) {\n'
          '        pending.add(chunk[index]);\n'
          '        pendingLow = start + index;\n'
          '        continue;\n'
          '      }\n'
          '      if (pending.isEmpty) continue;\n'
          '      if (visitLine(pending, pendingLow)) return;\n'
          '      pending.clear();\n'
          '      pendingLow = -1;\n'
          '    }\n'
          '    end = start;\n'
          '  }\n'
          '  if (pending.isNotEmpty) visitLine(pending, pendingLow);\n'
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

List<Method> _walRowsExtra() => [
  Method(
    (m) => m
      ..name = '_canonicalKeySlot'
      ..returns = refer('String')
      ..docs.add(
        '/// The canonical slot [key] is bucketed under.\n'
        '///\n'
        '/// Maps are sorted by their encoded key and composite values are\n'
        '/// encoded recursively, so a reordered composite Map addresses the\n'
        '/// same slot as the same Map in another insertion order; an Enum\n'
        '/// and a DateTime keep their canonical form. Everything else keeps\n'
        '/// `jsonEncode`\'s exact text, so rows written under the old slot\n'
        '/// are still found.\n',
      )
      ..requiredParameters.add(
        Parameter(
          (p) => p
            ..name = 'key'
            ..type = refer('Object?'),
        ),
      )
      ..body = Code(
        'if (key is Map) {\n'
        '  final entries = <MapEntry<String, String>>[\n'
        '    for (final entry in key.entries)\n'
        '      MapEntry<String, String>(jsonEncode(entry.key.toString()), _canonicalKeySlot(entry.value)),\n'
        '  ]..sort((a, b) => a.key.compareTo(b.key));\n'
        '  final parts = <String>[];\n'
        '  for (final entry in entries) {\n'
        "    parts.add(entry.key + ':' + entry.value);\n"
        '  }\n'
        "  return '{' + parts.join(',') + '}';\n"
        '}\n'
        'if (key is List) {\n'
        "  return '[' + key.map(_canonicalKeySlot).join(',') + ']';\n"
        '}\n'
        'if (key is Enum) {\n'
        '  return jsonEncode(key.name);\n'
        '}\n'
        'if (key is DateTime) {\n'
        '  return jsonEncode(key.toIso8601String());\n'
        '}\n'
        'return jsonEncode(key);',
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
];
