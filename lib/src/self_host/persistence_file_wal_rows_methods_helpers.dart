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
          'if (value is Enum) {\n'
          '  return jsonEncode(value.name);\n'
          '}\n'
          'if (value is DateTime) {\n'
          '  return jsonEncode(value.toIso8601String());\n'
          '}\n'
          'if (value is String || value is num || value is bool || value == null) {\n'
          '  return jsonEncode(value);\n'
          '}\n'
          'return _canonicalJson(jsonDecode(jsonEncode(value)));',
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
