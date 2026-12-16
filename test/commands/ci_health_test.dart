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

    test('a mutation caller outside diff mode is reported', () {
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
        contains('does not run the gate in diff mode'),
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
}
