import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/version.dart';

/// The Layer 3 manifest reader (ZCG-011 / issue #45).
///
/// The reader is the input-contract seam of the self-host emitter: it turns
/// `zuraffa_core`'s public-surface allowlist barrel into a deterministic
/// [Manifest] — the symbol set Layer 3 re-exports, plus the capability
/// and Flutter-bridge catalog the issue enumerates. The walk is an analyzer
/// AST walk (AGENTS.md rule 1), never a regex over source.
void main() {
  group('ManifestReader', () {
    late Directory root;
    late String barrel;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zcg_manifest_reader_');
      barrel = '${root.path}/zuraffa_core.dart';
      File(barrel).writeAsStringSync(
        '// fixture allowlist barrel\n'
        "export 'src/a.dart' show Alpha, Beta;\n"
        "export 'src/b.dart';\n"
        "export 'src/c.dart' hide Secret;\n",
      );
      _write(
        root,
        'src/a.dart',
        'class Alpha {}\nclass Beta {}\nclass Gamma {}\n',
      );
      _write(root, 'src/b.dart', "export 'sub/d.dart';\n");
      _write(
        root,
        'src/sub/d.dart',
        'class Delta {}\ntypedef Epsilon = int;\n',
      );
      _write(root, 'src/c.dart', 'class Visible {}\nclass Secret {}\n');
    });

    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    test('collects shown, followed and hidden export symbols, sorted', () {
      final manifest = ManifestReader(
        coreBarrelPath: barrel,
        coreVersion: '8.0.0-dev.1',
      ).read();

      // show Alpha, Beta (Gamma excluded); follow b.dart -> d.dart (Delta,
      // Epsilon); c.dart hide Secret -> Visible only.
      expect(manifest.publicSurface, [
        'Alpha',
        'Beta',
        'Delta',
        'Epsilon',
        'Visible',
      ]);
      expect(manifest.coreVersion, '8.0.0-dev.1');
    });

    test('skips an export target that does not exist', () {
      final missing = Directory('${root.path}/missing')..createSync();
      final path = '${missing.path}/barrel.dart';
      File(path).writeAsStringSync(
        "export 'src/present.dart';\n"
        "export 'src/absent.dart';\n",
      );
      _write(missing, 'src/present.dart', 'class Present {}\n');

      final manifest = ManifestReader(coreBarrelPath: path).read();

      // Issue #1478: the `||` guard returns before reading a missing target;
      // narrowing it to `&&` would read absent.dart and throw.
      expect(manifest.publicSurface, ['Present']);
    });

    test('terminates on a re-export cycle', () {
      final cycle = Directory('${root.path}/cycle')..createSync();
      final path = '${cycle.path}/barrel.dart';
      File(path).writeAsStringSync("export 'src/left.dart';\n");
      _write(cycle, 'src/left.dart', "export 'right.dart';\nclass Left {}\n");
      _write(cycle, 'src/right.dart', "export 'left.dart';\nclass Right {}\n");

      final manifest = ManifestReader(coreBarrelPath: path).read();

      // Issue #1478: the `||` guard returns on a visited file; narrowing it to
      // `&&` would re-follow the cycle until the stack overflows.
      expect(manifest.publicSurface, ['Left', 'Right']);
    });

    test('carries the capability catalog the manifest may declare', () {
      final manifest = ManifestReader(coreBarrelPath: barrel).read();

      expect(
        manifest.capabilities.map((c) => c.name).toList(),
        ManifestReader.kCapabilities,
      );
      // The session capability adapts to a typed adapter class + module stem.
      final session = manifest.capabilities.firstWhere(
        (c) => c.name == 'session',
      );
      expect(session.adapterClass, 'ZfaSessionAdapter');
      expect(session.moduleStem, 'session');
      // Every declared name must have an emitter — `secure_storage` and the
      // other v7 capabilities do not, so they are not declarable.
      expect(
        manifest.capabilities.map((c) => c.name),
        everyElement(isIn(CapabilityFactory.capabilityNames)),
      );
    });

    test('carries the five Flutter-bridge descriptors', () {
      final manifest = ManifestReader(coreBarrelPath: barrel).read();

      expect(
        manifest.bridges.map((b) => b.widgetClass).toList(),
        ManifestReader.kBridges,
      );
      final cleanView = manifest.bridges.first;
      expect(cleanView.widgetClass, 'CleanView');
      expect(cleanView.moduleStem, 'clean_view');
      // 'A' and 'Z' sit exactly on the 0x41/0x5A case boundaries and are
      // uppercase, so both must gain the separator.
      expect(
        WidgetBridgeDescriptor(widgetClass: 'CleanViewAZ').moduleStem,
        'clean_view_a_z',
      );
    });

    test('owns the Layer 3 runtime dependency boundary (no go_router)', () {
      final manifest = ManifestReader(coreBarrelPath: barrel).read();

      // The single owner of the boundary the emitter renders
      // (arrrrny/zuraffa_codegen#99): exactly what the emitted files import
      // (issue #128) — crypto (SHA-256 provider), uuid (random-id provider),
      // http (the sync axis's HTTP-JSON transport, #379) and sqlite3 (the
      // durable storage backend's native driver, #419). get_it / hive_ce are
      // not imported by any emitted file, so they are not declared; go_router
      // stays banned.
      expect(manifest.runtimeDependencies, {
        'crypto': '^3.0.0',
        'http': '^1.2.0',
        'sqlite3': '^3.0.0',
        'uuid': '^4.0.0',
      });
      expect(manifest.runtimeDependencies.keys, isNot(contains('go_router')));
    });

    test('is deterministic — two reads are equal', () {
      final reader = ManifestReader(
        coreBarrelPath: barrel,
        coreVersion: '8.0.0-dev.1',
      );
      expect(reader.read(), reader.read());
    });

    test('a fixture barrel with no pubspec falls back to the defaults', () {
      final manifest = ManifestReader(coreBarrelPath: barrel).read();
      expect(manifest.coreVersion, ManifestReader.defaultCoreVersion);
      expect(
        manifest.zorphyAnnotationConstraint,
        ManifestReader.defaultZorphyAnnotationConstraint,
      );
      expect(manifest.coreVersion, isNot(contains('git')));
      expect(manifest.coreVersion, isNot(contains('path')));
    });

    test('the default core pin is the hosted layerLine, not a frozen literal '
        '(issue #2059)', () {
      expect(
        ManifestReader.defaultCoreVersion,
        layerLine,
        reason:
            'the default must track layerLine so the facade never pins a '
            'drifted core line (issue #2059)',
      );
      expect(
        ManifestReader.defaultCoreVersion,
        isNot(contains('+')),
        reason: 'a + build suffix is not the prerelease line the kernel ships',
      );
    });

    test('captures extension type declarations in the public surface '
        '(issue #2059)', () {
      // Dart 3.3+ extension types are part of a library's public surface; the
      // analyzer AST walk must not silently drop them (issue #2059).
      final core = Directory('${root.path}/ext-core')
        ..createSync(recursive: true);
      File('${core.path}/pubspec.yaml').writeAsStringSync(
        'name: zuraffa_core\n'
        'version: 8.0.0-dev.12\n',
      );
      _write(core, 'lib/zuraffa_core.dart', "export 'src/ext.dart';\n");
      _write(
        core,
        'lib/src/ext.dart',
        'extension type const Tag(int value) {}\n'
            'class Plain {}\n',
      );

      final manifest = ManifestReader(
        coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
      ).read();

      expect(manifest.publicSurface, contains('Tag'));
      expect(manifest.publicSurface, contains('Plain'));
    });

    test(
      'a corrupt pubspec.yaml falls back instead of throwing (issue #2059)',
      () {
        // _readCorePin must catch YamlException and return the defaults rather
        // than letting a malformed pubspec kill the read (issue #2059).
        final core = Directory('${root.path}/core-corrupt')
          ..createSync(recursive: true);
        File('${core.path}/pubspec.yaml').writeAsStringSync(
          'name: zuraffa_core\n'
          'version: 8.0.0-dev.12\n'
          'dependencies: [unclosed\n',
        );
        _write(core, 'lib/zuraffa_core.dart', "export 'src/a.dart';\n");
        _write(core, 'lib/src/a.dart', 'class Alpha {}\n');

        final manifest = ManifestReader(
          coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
        ).read();

        expect(
          manifest.coreVersion,
          ManifestReader.defaultCoreVersion,
          reason:
              'a YamlException in _readCorePin must fall back to the '
              'defaults, not throw (issue #2059)',
        );
        expect(manifest.publicSurface, contains('Alpha'));
      },
    );

    test('an empty or non-string pin falls back to the default', () {
      final core = Directory('${root.path}/core3')..createSync(recursive: true);
      File('${core.path}/pubspec.yaml').writeAsStringSync(
        'name: zuraffa_core\n'
        "version: ''\n"
        'dependencies:\n'
        '  zorphy_annotation: 3\n',
      );
      _write(core, 'lib/zuraffa_core.dart', "export 'src/a.dart';\n");
      _write(core, 'lib/src/a.dart', 'class Alpha {}\n');

      final manifest = ManifestReader(
        coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
      ).read();

      expect(manifest.coreVersion, ManifestReader.defaultCoreVersion);
      expect(
        manifest.zorphyAnnotationConstraint,
        ManifestReader.defaultZorphyAnnotationConstraint,
      );
    });

    test(
      'the pins are derived from the core package the barrel belongs to',
      () {
        // <root>/core/lib/zuraffa_core.dart + <root>/core/pubspec.yaml, the
        // layout every resolved `zuraffa_core` dependency has.
        final core = Directory('${root.path}/core')
          ..createSync(recursive: true);
        File('${core.path}/pubspec.yaml').writeAsStringSync(
          'name: zuraffa_core\n'
          'version: 8.0.0-dev.12\n'
          'dependencies:\n'
          '  zorphy_annotation: ^3.3.1\n',
        );
        _write(core, 'lib/zuraffa_core.dart', "export 'src/a.dart';\n");
        _write(core, 'lib/src/a.dart', 'class Alpha {}\n');

        final manifest = ManifestReader(
          coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
        ).read();

        expect(
          manifest.coreVersion,
          '8.0.0-dev.12',
          reason:
              'the facade must pin the kernel it was read from, not a literal '
              'that drifts as the core line advances',
        );
        expect(
          manifest.zorphyAnnotationConstraint,
          '^3.3.1',
          reason:
              'the annotation floor must equal the kernel\'s own floor — a '
              'facade that declares a lower one resolves an incompatible pair',
        );
        expect(manifest.publicSurface, contains('Alpha'));
      },
    );

    test('only a non-blank String constraint is derived from the core', () {
      // The derived pin is `zorphy is String && zorphy.trim().isNotEmpty`:
      // each row below satisfies exactly one operand, so it distinguishes the
      // conjunction from a disjunction (issue #1143).
      const cases = <String, String>{
        'empty': 'zorphy_annotation: ""\n',
        'whitespace': 'zorphy_annotation: "   "\n',
        'non-string': 'zorphy_annotation: 42\n',
      };
      for (final entry in cases.entries) {
        final core = Directory('${root.path}/pin-${entry.key}')
          ..createSync(recursive: true);
        File('${core.path}/pubspec.yaml').writeAsStringSync(
          'name: zuraffa_core\n'
          'version: 8.0.0-dev.12\n'
          'dependencies:\n'
          '  ${entry.value}',
        );
        _write(core, 'lib/zuraffa_core.dart', 'class Alpha {}\n');

        final manifest = ManifestReader(
          coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
        ).read();

        expect(
          manifest.zorphyAnnotationConstraint,
          ManifestReader.defaultZorphyAnnotationConstraint,
          reason:
              'a ${entry.key} constraint is not a usable pin: the facade must '
              'fall back to the documented default, never declare it',
        );
      }
    });

    test('a blank or non-string version pin falls back to the default', () {
      // The guard is `version is String && version.trim().isNotEmpty`: a
      // pubspec whose version is empty, whitespace, or not a string at all
      // must fall back, never pin the facade to a blank version.
      const cases = [('empty', "''"), ('blank', "'   '"), ('non-string', '42')];
      for (final (name, literal) in cases) {
        final core = Directory('${root.path}/core-$name')
          ..createSync(recursive: true);
        File('${core.path}/pubspec.yaml').writeAsStringSync(
          'name: zuraffa_core\n'
          'version: $literal\n',
        );
        _write(core, 'lib/zuraffa_core.dart', 'class Alpha {}\n');

        final manifest = ManifestReader(
          coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
        ).read();

        expect(
          manifest.coreVersion,
          ManifestReader.defaultCoreVersion,
          reason: 'a $name version pin is not a version to pin the facade to',
        );
      }
    });

    test('an explicit pin wins over the derived one', () {
      final core = Directory('${root.path}/core2')..createSync(recursive: true);
      File('${core.path}/pubspec.yaml').writeAsStringSync(
        'name: zuraffa_core\n'
        'version: 8.0.0-dev.99\n'
        'dependencies:\n'
        '  zorphy_annotation: ^9.9.9\n',
      );
      _write(core, 'lib/zuraffa_core.dart', 'class Alpha {}\n');

      final manifest = ManifestReader(
        coreBarrelPath: '${core.path}/lib/zuraffa_core.dart',
        coreVersion: '8.0.0-dev.1',
        zorphyAnnotationConstraint: '^3.0.2',
      ).read();

      expect(manifest.coreVersion, '8.0.0-dev.1');
      expect(manifest.zorphyAnnotationConstraint, '^3.0.2');
    });
  });
}

void _write(Directory root, String rel, String content) {
  final file = File('${root.path}/$rel');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
