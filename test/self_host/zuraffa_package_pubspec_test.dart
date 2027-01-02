import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// Pairing test for the emitted pubspec (AGENTS.md rule 11): the dependency
/// derivation and the version/constraint lines are asserted here.
void main() {
  const manifest = Manifest(
    coreVersion: '8.0.0-dev.1',
    publicSurface: ['Result'],
    capabilities: [CapabilityDescriptor(name: 'clock')],
    bridges: [],
  );

  String pubspec(Manifest m) => ZuraffaPackageEmitter()
      .emit(m)
      .firstWhere((operation) => operation.path == 'pubspec.yaml')
      .content!;

  test('the pubspec is named, versioned and points at the canonical repo', () {
    final source = pubspec(manifest);
    expect(source, startsWith('name: zuraffa\n'));
    expect(source, contains('version: 8.0.0-dev.1'));
    expect(source, contains('repository: https://github.com/arrrrny/zuraffa'));
    expect(source, contains('sdk: $emittedSdkConstraint'));
  });

  test('zuraffa_core is a compatible range, never an exact pin', () {
    expect(pubspec(manifest), contains("zuraffa_core: '>=8.0.0-dev.1 <9.0.0'"));
  });

  test(
    'every package: import of the emitted files is a declared dependency',
    () {
      final operations = ZuraffaPackageEmitter().emit(manifest);
      final uri = RegExp(r"""(?:import|export)\s+'package:([^/']+)/""");
      final imported = <String>{
        for (final operation in operations)
          if (operation.path.endsWith('.dart'))
            for (final match in uri.allMatches(operation.content!))
              match.group(1)!,
      };
      final source = pubspec(manifest);
      final declared = <String>{
        for (final line in source.split('\n'))
          if (line.startsWith('  ') &&
              !line.startsWith('    ') &&
              line.contains(': ') &&
              !line.startsWith('  sdk:'))
            line.trim().split(':').first,
      };

      final missing = imported.difference(declared).difference({'zuraffa'});
      expect(missing, isEmpty);
      expect(imported, contains('zuraffa'));
      expect(source, contains('  test: ^1.25.0'));
      expect(source, contains('  lints: ^6.1.0'));
    },
  );

  test(
    'the zorphy_annotation constraint is the floor when the kernel trails',
    () {
      final source = pubspec(
        const Manifest(
          coreVersion: '8.0.0-dev.1',
          publicSurface: ['Result'],
          capabilities: [],
          bridges: [],
          zorphyAnnotationConstraint: '^3.0.0',
        ),
      );
      expect(
        source,
        contains('zorphy_annotation: $packageZorphyAnnotationConstraint'),
      );
    },
  );

  test('a kernel pin above the floor is kept verbatim', () {
    final source = pubspec(
      const Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: ['Result'],
        capabilities: [],
        bridges: [],
        zorphyAnnotationConstraint: '>=4.0.0 <5.0.0',
      ),
    );
    expect(source, contains("zorphy_annotation: '>=4.0.0 <5.0.0'"));
  });

  test('a partial overlap emits the intersection itself', () {
    final source = pubspec(
      Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result'],
        capabilities: const [],
        bridges: const [],
        zorphyAnnotationConstraint: '>=3.11.7 <3.11.10',
      ),
    );
    expect(source, contains("zorphy_annotation: '>=3.11.9 <3.11.10'"));
  });

  // Forklift issue #2630: the sibling of the emitted companion pubspec
  // (zuraffa_flutter_testing.dart) shares the identical
  // `_zorphyAnnotationConstraint` selection. Its zorphy_annotation tests cover
  // the ==floor and isEmpty branches but not the `== declared && !empty`
  // branch — the branch where the builtin.or_0 (|| -> &&) mutant rewrites the
  // output. '^3.12.0' intersects the '^3.11.9' floor to itself and is not
  // the floor, so the original emits the manifest string verbatim and the
  // mutant emits the canonicalized '>=3.12.0 <4.0.0'.
  test('a kernel pin inside the floor is kept verbatim (forklift #2630)', () {
    final source = pubspec(
      Manifest(
        coreVersion: '8.0.0-dev.1',
        publicSurface: const ['Result'],
        capabilities: const [],
        bridges: const [],
        zorphyAnnotationConstraint: '^3.12.0',
      ),
    );
    expect(
      source,
      contains('zorphy_annotation: ^3.12.0'),
      reason:
          'forklift #2630: the == declared branch must emit the manifest '
          'string `^3.12.0` verbatim; the builtin.or_0 mutant (|| -> &&) '
          'falls through to intersection.toString() and emits the '
          'canonicalized `>=3.12.0 <4.0.0`',
    );
  });

  test(
    'the facade dev_dependencies declare zuraffa_ci for the reusable CI engine',
    () {
      final source = pubspec(manifest);
      // Exactly one zuraffa_ci line: the duplicate this test used to allow
      // made the emitted pubspec invalid YAML ("Duplicate mapping key" from
      // `dart pub get`), so the facade must emit the ^1.5.16 line once.
      expect(source, contains('  zuraffa_ci: ^1.5.16'));
      expect(source, isNot(contains('  zuraffa_ci: ^1.5.7')));
      expect(
        source,
        contains(
          '# The local + hosted CI engine: `scripts/local_ci.sh` drives the '
          'engine and',
        ),
        reason:
            'the explanatory comment zuraffa_core uses is emitted with it '
            '(issue #1879)',
      );
    },
  );
}
