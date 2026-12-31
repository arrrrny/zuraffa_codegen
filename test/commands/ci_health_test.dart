import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/commands/ci_health.dart';

/// Unit tests for the doctor's Day-1 CI health check (issue #760).
///
/// The check is a pure function of the tree: it flags unpinned workflow refs,
/// a missing `permissions:` block, and a missing zci / mutation-gate setup.
void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('zfa_ci_health_');
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  void write(String relative, String content) {
    final file = File(p.join(root.path, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  String pinnedRef() => '@${'a' * 40}';

  /// The complete wiring a fresh scaffold writes.
  void writeWiring() {
    write(
      '.github/workflows/ci.yml',
      'name: CI\n'
          'on:\n'
          '  pull_request:\n'
          'permissions:\n'
          '  contents: read\n'
          'jobs:\n'
          '  ci:\n'
          '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
          '${pinnedRef()}\n',
    );
    write(
      '.github/workflows/mutation.yml',
      'name: mutation\n'
          'on: [pull_request]\n'
          'permissions:\n'
          '  contents: read\n'
          'jobs:\n'
          '  mutation:\n'
          '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
          'reusable-mutation.yml${pinnedRef()}\n'
          '    with:\n'
          '      mode: diff\n'
          '      auto-scope: true\n',
    );
    write('scripts/local_ci.sh', '#!/usr/bin/env sh\n');
    write('hooks/pre_commit.sh', '#!/usr/bin/env bash\n');
    write('hooks/pre_push.sh', '#!/usr/bin/env bash\n');
    write(
      'pubspec.yaml',
      'name: demo_app\n'
          'dev_dependencies:\n'
          '  zuraffa_ci: ^1.0.0\n'
          '  zuraffa_mutation_gate: ^0.12.0\n',
    );
  }

  List<String> findings() => [
    for (final finding in CiHealth(root: root.path).findings())
      finding.toString(),
  ];

  group('CiHealth', () {
    test('a fully wired tree is clean', () {
      writeWiring();

      expect(findings(), isEmpty);
    });

    test('a missing workflows directory is reported', () {
      final messages = findings();

      expect(
        messages.join('\n'),
        contains('no GitHub workflows: Day-1 CI is not wired'),
      );
      expect(messages.join('\n'), contains('no zuraffa_ci caller'));
      expect(messages.join('\n'), contains('no mutation caller'));
      expect(messages.join('\n'), contains('no local gate'));
    });

    test('an unpinned action tag is reported', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '@master\n',
      );

      expect(
        findings().join('\n'),
        contains('unpinned action "arrrrny/zuraffa_ci'),
      );
    });

    test('a short SHA is not a pin', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '@abc1234\n',
      );

      expect(findings().join('\n'), contains('unpinned action'));
    });

    test('a missing permissions block is reported', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n',
      );

      expect(
        findings().join('\n'),
        contains('missing a least-privilege `permissions:` block'),
      );
    });

    test('write-all is not least privilege', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions: write-all\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n',
      );

      expect(
        findings().join('\n'),
        contains('`permissions: write-all` is not least privilege'),
      );
    });

    test('a job-level permissions block is accepted', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'on:\n'
            '  pull_request:\n'
            'jobs:\n'
            '  ci:\n'
            '    permissions:\n'
            '      contents: read\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n',
      );

      expect(findings(), isEmpty);
    });

    test('a ci.yml that does not call zuraffa_ci is reported', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    runs-on: ubuntu-latest\n',
      );

      expect(
        findings().join('\n'),
        contains('does not call a zuraffa_ci reusable workflow'),
      );
    });

    test('a mutation caller outside a wired mode is reported', () {
      writeWiring();
      write(
        '.github/workflows/mutation.yml',
        'name: mutation\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  mutation:\n'
            '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml${pinnedRef()}\n'
            '    with:\n'
            '      mode: sharded\n',
      );

      expect(
        findings().join('\n'),
        contains(
          'does not run the gate in a wired mode: diff, or sharded with a scope manifest',
        ),
      );
    });

    test('a sharded mutation caller with a scope manifest is not reported', () {
      writeWiring();
      write(
        '.github/workflows/mutation.yml',
        'name: mutation\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  mutation:\n'
            '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml${pinnedRef()}\n'
            '    with:\n'
            '      mode: sharded\n'
            '      scope: mutation-scope.xml\n',
      );
      write(
        'mutation-scope.xml',
        '<?xml version="1.0"?>\n'
            '<mutations version="1.2"><files><file>lib/src/a.dart</file></files></mutations>',
      );

      expect(
        findings().join('\n'),
        isNot(contains('does not run the gate in a wired mode')),
      );
    });

    test('a pubspec without the gate packages is reported', () {
      writeWiring();
      write('pubspec.yaml', 'name: demo_app\n');

      final joined = findings().join('\n');

      expect(joined, contains('dev_dependencies does not declare zuraffa_ci'));
      expect(
        joined,
        contains('dev_dependencies does not declare zuraffa_mutation_gate'),
      );
    });

    test('a dependency_overrides entry does not satisfy dev_dependencies', () {
      writeWiring();
      write(
        'pubspec.yaml',
        'name: demo_app\n'
            'dependency_overrides:\n'
            '  zuraffa_ci: ^1.0.0\n'
            '  zuraffa_mutation_gate: ^0.12.0\n',
      );

      final joined = findings().join('\n');

      expect(joined, contains('dev_dependencies does not declare zuraffa_ci'));
      expect(
        joined,
        contains('dev_dependencies does not declare zuraffa_mutation_gate'),
      );
    });

    test('the findings are deterministic', () {
      writeWiring();
      write('.github/workflows/ci.yml', 'name: CI\n');

      expect(findings(), findings());
    });
  });

  group('repository root resolution (issue #1348)', () {
    String ciWorkflow() =>
        'name: CI\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  ci:\n'
        '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
        '${pinnedRef()}\n';

    String mutationWorkflow() =>
        'name: mutation\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  mutation:\n'
        '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
        'reusable-mutation.yml${pinnedRef()}\n'
        '    with:\n'
        '      mode: diff\n';

    /// The package-local half of the wiring: local gate, hooks, dev deps.
    void writePackageWiring(String package) {
      write('$package/scripts/local_ci.sh', '#!/usr/bin/env sh\n');
      write('$package/hooks/pre_commit.sh', '#!/usr/bin/env bash\n');
      write('$package/hooks/pre_push.sh', '#!/usr/bin/env bash\n');
      write(
        '$package/pubspec.yaml',
        'name: demo_package\n'
            'dev_dependencies:\n'
            '  zuraffa_ci: ^1.4.0\n'
            '  zuraffa_mutation_gate: ^0.17.0\n',
      );
    }

    test('a package nested in a checkout is checked against the root', () {
      Directory(p.join(root.path, '.git')).createSync();
      write('.github/workflows/ci-v8.yml', ciWorkflow());
      write('.github/workflows/mutation-v8.yml', mutationWorkflow());
      writePackageWiring('packages/demo');

      final package = p.join(root.path, 'packages', 'demo');

      expect(CiHealth(root: package).findings(), isEmpty);
    });

    test('local artifacts kept at the repository root are accepted', () {
      Directory(p.join(root.path, '.git')).createSync();
      write('.github/workflows/ci-v8.yml', ciWorkflow());
      write('.github/workflows/mutation-v8.yml', mutationWorkflow());
      write('scripts/local_ci.sh', '#!/usr/bin/env sh\n');
      write('hooks/pre_commit.sh', '#!/usr/bin/env bash\n');
      write('hooks/pre_push.sh', '#!/usr/bin/env bash\n');
      write(
        'pubspec.yaml',
        'name: workspace\n'
            'dev_dependencies:\n'
            '  zuraffa_ci: ^1.4.0\n'
            '  zuraffa_mutation_gate: ^0.17.0\n',
      );
      final package = Directory(p.join(root.path, 'packages', 'demo'))
        ..createSync(recursive: true);

      expect(CiHealth(root: package.path).findings(), isEmpty);
    });

    test('a package that is its own repository root keeps reporting', () {
      Directory(p.join(root.path, '.git')).createSync();

      final messages = findings().join('\n');

      expect(messages, contains('no GitHub workflows: Day-1 CI is not wired'));
      expect(messages, contains('no zuraffa_ci caller'));
      expect(messages, contains('no mutation caller'));
    });

    test('a workflow beside the package does not count as wiring', () {
      Directory(p.join(root.path, '.git')).createSync();
      write('packages/demo/.github/workflows/ci.yml', ciWorkflow());
      write('packages/demo/.github/workflows/mutation.yml', mutationWorkflow());

      final messages = [
        for (final finding in CiHealth(
          root: p.join(root.path, 'packages', 'demo'),
        ).findings())
          finding.toString(),
      ].join('\n');

      expect(messages, contains('no GitHub workflows: Day-1 CI is not wired'));
      expect(messages, contains('no zuraffa_ci caller'));
      expect(messages, contains('no mutation caller'));
    });

    test('a directory outside a checkout is its own root', () {
      expect(CiHealth.findRepositoryRoot(root.path), root.path);
    });

    test('a .git file (worktree or submodule) marks the root too', () {
      File(p.join(root.path, '.git')).writeAsStringSync('gitdir: /elsewhere\n');
      final package = Directory(p.join(root.path, 'examples', 'demo'))
        ..createSync(recursive: true);

      expect(CiHealth.findRepositoryRoot(package.path), root.path);
    });
  });

  group('structural YAML parsing (issue #2183)', () {
    /// A wired ci.yml whose only mention of the zuraffa_ci caller is a
    /// comment — the comment must not satisfy the wiring.
    String commentedCiCaller() =>
        'name: CI\n'
        'on:\n'
        '  pull_request:\n'
        'permissions:\n'
        '  contents: read\n'
        'jobs:\n'
        '  ci:\n'
        '    runs-on: ubuntu-latest\n'
        '    # previously: uses: arrrrny/zuraffa_ci/.github/workflows/'
        'reusable-dart.yml${pinnedRef()}\n'
        '    steps:\n'
        '      - uses: actions/checkout@${'b' * 40}\n';

    test('a commented-out zuraffa_ci caller does not satisfy the wiring', () {
      writeWiring();
      write('.github/workflows/ci.yml', commentedCiCaller());

      expect(
        findings().join('\n'),
        contains('does not call a zuraffa_ci reusable workflow'),
      );
      // The finding keeps its path: message order (the constructor is not
      // swappable) — an exact ordered assertion, not a loose contains.
      expect(
        findings().join('\n'),
        contains(
          '.github/workflows/ci.yml: does not call a zuraffa_ci '
          'reusable workflow',
        ),
      );
    });

    test('a quoted pinned step action is not reported unpinned', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'on:\n'
            '  pull_request:\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n'
            '  test:\n'
            '    runs-on: ubuntu-latest\n'
            '    steps:\n'
            '      - uses: "actions/checkout@${'b' * 40}"\n'
            '        with:\n'
            '          ref: main\n',
      );

      expect(findings(), isEmpty);
    });

    test('a uses line inside a run block scalar is not an action ref', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n'
            '  lint:\n'
            '    runs-on: ubuntu-latest\n'
            '    steps:\n'
            '      - run: |\n'
            '          uses: actions/checkout@v4\n'
            '      - uses: actions/checkout@${'b' * 40}\n',
      );

      expect(findings(), isEmpty);
    });

    test('a quoted diff mode counts as a wired mutation caller', () {
      writeWiring();
      write(
        '.github/workflows/mutation.yml',
        'name: mutation\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  mutation:\n'
            '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml${pinnedRef()}\n'
            '    with:\n'
            "      mode: 'diff'\n",
      );

      expect(findings(), isEmpty);
    });

    test('a commented-out mutation caller is not wired', () {
      writeWiring();
      write(
        '.github/workflows/mutation.yml',
        'name: mutation\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  mutation:\n'
            '    runs-on: ubuntu-latest\n'
            '    # uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml${pinnedRef()}\n'
            '    with:\n'
            '      mode: diff\n',
      );

      expect(
        findings().join('\n'),
        contains('does not call the reusable mutation gate'),
      );
    });

    test('an unpinned step action is reported', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n'
            '  test:\n'
            '    runs-on: ubuntu-latest\n'
            '    steps:\n'
            '      - uses: actions/checkout@v4\n',
      );

      expect(
        findings().join('\n'),
        contains('unpinned action "actions/checkout@v4"'),
      );
    });

    test(
      'a local composite action or docker image is not a repository ref',
      () {
        writeWiring();
        write(
          '.github/workflows/ci.yml',
          'name: CI\n'
              'permissions:\n'
              '  contents: read\n'
              'jobs:\n'
              '  ci:\n'
              '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
              '${pinnedRef()}\n'
              '  test:\n'
              '    runs-on: ubuntu-latest\n'
              '    steps:\n'
              '      - uses: ./.github/actions/local\n'
              '      - uses: docker://alpine:3.19\n',
        );

        expect(findings(), isEmpty);
      },
    );

    test('a job-level write-all is not least privilege', () {
      writeWiring();
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci:\n'
            '    uses: arrrrny/zuraffa_ci/.github/workflows/reusable-dart.yml'
            '${pinnedRef()}\n'
            '  deploy:\n'
            '    runs-on: ubuntu-latest\n'
            '    permissions: write-all\n'
            '    steps:\n'
            '      - run: echo hi\n',
      );

      expect(
        findings().join('\n'),
        contains('`permissions: write-all` is not least privilege'),
      );
    });

    test('the text fallback skips local actions and docker images', () {
      writeWiring();
      // Invalid YAML (unclosed flow mapping) so the text checks run; the
      // local action line must not be reported unpinned by them (#2183).
      write(
        '.github/workflows/ci.yml',
        'name: CI\n'
            'permissions:\n'
            '  contents: read\n'
            'jobs:\n'
            '  ci: [\n'
            '    uses: ./.github/actions/local\n',
      );

      expect(
        findings().join('\n'),
        isNot(contains('unpinned action "./.github/actions/local"')),
      );
    });

    test(
      'a file that is not a YAML mapping still reports text-visible pins',
      () {
        writeWiring();
        // Unclosed flow mapping: invalid YAML, so only the text checks can see
        // the pin. The caller check still fails closed on it.
        write(
          '.github/workflows/ci.yml',
          'name: CI\n'
              'permissions:\n'
              '  contents: read\n'
              'jobs:\n'
              '  ci: [\n'
              '    uses: actions/checkout@v4\n',
        );

        expect(
          findings().join('\n'),
          contains('unpinned action "actions/checkout@v4"'),
        );
      },
    );
  });
}
