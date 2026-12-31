import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

/// Builds a throwaway package layout from [files] (repo-relative path ->
/// contents) and returns its root; removed when the test finishes. The scan
/// runs against real files on disk, never a stub.
Directory _fixture(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('tdd_verify_audit_');
  addTearDown(() => root.deleteSync(recursive: true));
  files.forEach((rel, content) {
    final file = File(p.join(root.path, rel));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  });
  return root;
}

void main() {
  test('scanProductionFiles includes non-barrel lib/*.dart files in addition to lib/src/**/*.dart', () {
    final root = _fixture({
      // a paired lib/src source: the mirror convention drops lib/src/
      // (lib/src/engine.dart <-> test/engine_test.dart), so it is not reported
      'lib/src/engine.dart': 'int engine() => 1;\n',
      'test/engine_test.dart': 'void main() {}\n',
      // an unpaired lib/src source: lib/src/** stays in scope
      'lib/src/unpaired.dart': 'int unpaired() => 2;\n',
      // a non-barrel TOP-LEVEL lib file with no test: the #2317 case
      'lib/sample_engine.dart': 'int sample() => 3;\n',
      // a pure barrel: excluded by content, not by a hardcoded allowlist
      'lib/zuraffa_codegen.dart': "library;\n\nexport 'src/engine.dart';\n",
    });

    final unpaired = scanProductionFiles(root.path);

    expect(
      unpaired,
      contains('lib/sample_engine.dart'),
      reason: 'a non-barrel top-level lib/*.dart is a pairing unit',
    );
    expect(
      unpaired,
      contains('lib/src/unpaired.dart'),
      reason: 'lib/src/** is still in scope',
    );
    expect(
      unpaired,
      isNot(contains('lib/src/engine.dart')),
      reason: 'a paired source is not reported',
    );
    expect(
      unpaired,
      isNot(contains('lib/zuraffa_codegen.dart')),
      reason: 'a pure export barrel is excluded',
    );
  });

  test('barrel-only lib/zuraffa_codegen.dart with only export directives remains excluded', () {
    final root = _fixture({
      'lib/zuraffa_codegen.dart': "library;\n\nexport 'src/engine.dart';\n",
    });

    // If the barrel were treated as a normal source it would be flagged
    // (no test); content-based barrel exclusion keeps it out.
    expect(
      scanProductionFiles(root.path),
      isEmpty,
      reason: 'a barrel-only lib/ is not a pairing unit and needs no mirror',
    );
  });
}
