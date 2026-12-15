/// The public API surface golden (`api.txt`).
///
/// `lib/zuraffa_codegen.dart` is the package's public facade: every symbol a
/// consumer can import comes through one of its `export` directives. The
/// facade is therefore the API, and `api.txt` pins it line by line.
///
/// A change to either side is an API change: add the export and the golden in
/// the same PR, and let a reviewer see the diff. A silently dropped export is
/// a breaking change that no compiler catches for downstream packages until
/// they fail to resolve a symbol.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';

const String _facade = 'lib/zuraffa_codegen.dart';
const String _golden = 'api.txt';

/// The `export` URIs the facade declares, in declaration order.
List<String> facadeExports(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  return [
    for (final directive in unit.directives.whereType<ExportDirective>())
      ?directive.uri.stringValue,
  ];
}

/// The golden's entries: `#` comments and blank lines are documentation.
List<String> goldenEntries(String source) => [
  for (final line in source.split('\n'))
    if (line.trim().isNotEmpty && !line.trimLeft().startsWith('#')) line.trim(),
];

void main() {
  final exports = facadeExports(File(_facade).readAsStringSync());
  final golden = goldenEntries(File(_golden).readAsStringSync());

  test('api.txt pins the facade export surface', () {
    final expected = [...exports]..sort();
    expect(
      golden,
      expected,
      reason:
          'The public API changed. If the change is intended, rewrite '
          '$_golden so it lists exactly these export URIs (sorted, one per '
          'line):\n${expected.map((e) => '  $e').join('\n')}\n'
          'If it is not intended, restore the missing export in $_facade.',
    );
  });

  test('api.txt is sorted and duplicate-free', () {
    expect(golden, List<String>.from(golden)..sort());
    expect(golden.toSet().length, golden.length);
  });

  test('every facade export resolves to a library on disk', () {
    final missing = [
      for (final uri in exports)
        if (!File('lib/$uri').existsSync()) uri,
    ];
    expect(
      missing,
      isEmpty,
      reason: 'The facade exports libraries that do not exist: $missing',
    );
  });
}
