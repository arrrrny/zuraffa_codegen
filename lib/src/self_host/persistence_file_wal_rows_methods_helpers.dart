part of 'persistence_file_wal_rows_emitters.dart';

/// Tail of PersistenceFileWalRowsMethods moved here as whole list
/// entries by the #2558 module-size decomposition.
extension WalLateParts on PersistenceFactoryTarget {
  List<Method> _lateWalMethods() => [
    Method(
      (m) => m
        ..name = '_canonicalJson'
        ..static = true
        ..returns = refer('String')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'value'
              ..type = refer('Object?'),
          ),
        )
        ..docs.add(
          '/// Canonical JSON: object keys are sorted lexicographically and\n'
          '/// nested containers keep that order, so equal values always\n'
          '/// produce equal strings; this is the slot key for unordered Maps.\n',
        )
        ..body = Code(
          'if (value is Map) {\n'
          '  final entries = value.entries.toList()\n'
          '    ..sort((a, b) => jsonEncode(a.key).compareTo(jsonEncode(b.key)));\n'
          '  final parts = <String>[\n'
          '    for (final entry in entries) jsonEncode(entry.key) + ":" + _canonicalJson(entry.value),\n'
          '  ];\n'
          '  return "{" + parts.join(",") + "}";\n'
          '}\n'
          'if (value is List) {\n'
          '  final parts = <String>[\n'
          '    for (final element in value) _canonicalJson(element),\n'
          '  ];\n'
          '  return "[" + parts.join(",") + "]";\n'
          '}\n'
          'return jsonEncode(value);',
        ),
    ),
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
          '/// and a DateTime keep their canonical form. Every part — key and\n'
          '/// value alike — is encoded as its JSON value, never through\n'
          '/// `toString()`, so a nested Map sub-key stays distinct from a\n'
          '/// String that merely equals its `toString()` (zuraffa_codegen#2712, matching\n'
          '/// the core contract that the key JSON encoding identifies the row,\n'
          '/// never its toString()). Everything else keeps\n'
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
          '      MapEntry<String, String>(_canonicalKeySlot(entry.key), _canonicalKeySlot(entry.value)),\n'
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
          'return _canonicalJson(jsonDecode(jsonEncode(key)));',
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
}
