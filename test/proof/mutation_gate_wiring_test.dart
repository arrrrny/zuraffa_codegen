import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/proof/mutation_gate_wiring.dart';

/// The single definition of "the mutation gate is wired" (#2231): `mode: diff`,
/// or `mode: sharded` with a committed `scope` manifest that exists and
/// declares the files to sweep. Every case builds a real workflow YAML through
/// the real parser and a real manifest on disk — no masking stubs.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_mutation_wiring_');
  });
  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  YamlMap? parseWorkflow(String yaml) {
    final document = loadYaml(yaml);
    return document is YamlMap ? document : null;
  }

  void writeManifest(String content, [String name = 'mutation-scope.xml']) {
    final file = File(p.join(root.path, name));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  test('accepts mode: diff', () {
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: diff
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNull);
  });

  test('accepts mode: sharded with a scope manifest that declares files', () {
    writeManifest('''
<?xml version="1.0" encoding="UTF-8"?>
<mutations version="1.2">
  <files>
    <file>lib/src/a.dart</file>
    <file>lib/src/b.dart</file>
  </files>
  <commands>
    <command group="test">dart test test/mutation</command>
  </commands>
</mutations>
''');
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNull);
  });

  test('accepts the emitted shard-config shape with a comment header', () {
    // The real `--emit-shard-config` output carries a comment header that
    // mentions `<target>`; comments must not interfere with the `<files>`
    // section that actually declares the shard.
    writeManifest('''
<?xml version="1.0" encoding="UTF-8"?>
<!--
  mutation-scope.xml — the up-front mutation gate's scope. Each later wave
  widens <target> as its emitters land; the pattern builders are not listed as
  targets.
-->
<mutations version="1.2">
  <files>
    <file>lib/src/core/builder.dart</file>
  </files>
  <commands>
    <command group="test">dart test test/core/builder</command>
  </commands>
</mutations>
''');
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNull);
  });

  test('accepts an absolute scope path', () {
    final absolute = p.join(root.path, 'absolute-scope.xml');
    File(absolute).writeAsStringSync(
      '<mutations version="1.2"><files><file>lib/src/a.dart</file></files></mutations>',
    );
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: $absolute
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNull);
  });

  test('rejects mode: sharded without a scope', () {
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
''');

    final gap = mutationGateWiringGap(workflow, root: root.path);
    expect(gap, isNotNull);
    expect(gap, contains('scope'));
  });

  test('rejects mode: sharded when the scope manifest is missing', () {
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: does-not-exist.xml
''');

    final gap = mutationGateWiringGap(workflow, root: root.path);
    expect(gap, isNotNull);
    expect(gap, contains('does-not-exist.xml'));
  });

  test('rejects mode: sharded when the scope manifest is a directory', () {
    Directory(p.join(root.path, 'scope-dir')).createSync();
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: scope-dir
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNotNull);
  });

  test('rejects a scope manifest that declares no files', () {
    writeManifest('<mutations version="1.2"><files></files></mutations>');
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    final gap = mutationGateWiringGap(workflow, root: root.path);
    expect(gap, isNotNull);
    expect(gap, contains('mutation-scope.xml'));
  });

  test('rejects a scope manifest that only declares targets', () {
    // The repo never declares a `<target>` manifest: it hides its own
    // contents, so a target-only scope is not a usable scope manifest.
    writeManifest(
      '<mutations version="1.2"><targets><target>lib/src</target></targets></mutations>',
    );
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNotNull);
  });

  test('rejects a scope manifest whose file entry is comment-only', () {
    // A commented-out `<file>` must not satisfy the manifest: the check reads
    // code, not prose (#2086), so the stripped empty `<files>` is rejected.
    writeManifest('''
<!-- <file>lib/commented-out.dart</file> -->
<mutations version="1.2"><files></files></mutations>
''');
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNotNull);
  });

  test('rejects a scope manifest with an unclosed files section', () {
    writeManifest('<mutations version="1.2"><files><file>lib/a.dart</file>');
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      mode: sharded
      scope: mutation-scope.xml
''');

    expect(mutationGateWiringGap(workflow, root: root.path), isNotNull);
  });

  test('reports mode: diff when the workflow sets no mode', () {
    final workflow = parseWorkflow('''
jobs:
  mutation:
    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml@${'a' * 40}
    with:
      auto-scope: true
''');

    final gap = mutationGateWiringGap(workflow, root: root.path);
    expect(gap, isNotNull);
    expect(gap, contains('mode: diff'));
  });

  test('reports mode: diff for a null workflow', () {
    expect(
      mutationGateWiringGap(null, root: root.path),
      contains('mode: diff'),
    );
  });

  test('reports mode: diff when the workflow is not a mapping', () {
    final workflow = loadYaml('- just\n- a list\n');
    expect(
      mutationGateWiringGap(
        workflow is YamlMap ? workflow : null,
        root: root.path,
      ),
      contains('mode: diff'),
    );
  });
}
