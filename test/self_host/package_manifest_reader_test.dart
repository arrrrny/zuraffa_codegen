import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/package_manifest_reader.dart';

/// The Layer 3 manifest reader (ZCG-011 / issue #45).
///
/// The reader is the input-contract seam of the self-host emitter: it turns
/// `zuraffa_core`'s public-surface allowlist barrel into a deterministic
/// [ZfaPackageManifest] — the symbol set Layer 3 re-exports, plus the capability
/// and Flutter-bridge catalog the issue enumerates. The walk is an analyzer
/// AST walk (AGENTS.md rule 1), never a regex over source.
void main() {
  group('ZfaPackageManifestReader', () {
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
      final manifest = ZfaPackageManifestReader(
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

    test('carries the nine-capability catalog the issue enumerates', () {
      final manifest = ZfaPackageManifestReader(coreBarrelPath: barrel).read();

      expect(
        manifest.capabilities.map((c) => c.name).toList(),
        ZfaPackageManifestReader.kCapabilities,
      );
      // The session capability adapts to a typed adapter class + module stem.
      final session = manifest.capabilities.firstWhere(
        (c) => c.name == 'session',
      );
      expect(session.adapterClass, 'ZfaSessionAdapter');
      expect(session.moduleStem, 'session');
      final secureStorage = manifest.capabilities.firstWhere(
        (c) => c.name == 'secure_storage',
      );
      expect(secureStorage.adapterClass, 'ZfaSecureStorageAdapter');
    });

    test('carries the five Flutter-bridge descriptors', () {
      final manifest = ZfaPackageManifestReader(coreBarrelPath: barrel).read();

      expect(
        manifest.bridges.map((b) => b.widgetClass).toList(),
        ZfaPackageManifestReader.kBridges,
      );
      final cleanView = manifest.bridges.first;
      expect(cleanView.widgetClass, 'CleanView');
      expect(cleanView.moduleStem, 'clean_view');
    });

    test('owns the Layer 3 runtime dependency boundary (no go_router)', () {
      final manifest = ZfaPackageManifestReader(coreBarrelPath: barrel).read();

      // The single owner of the boundary the emitter renders
      // (arrrrny/zuraffa_codegen#99): exactly what the emitted files import
      // (issue #128) — crypto (SHA-256 provider) and uuid (random-id
      // provider). get_it / hive_ce / sqlite3 are not imported by any emitted
      // file, so they are not declared; go_router stays banned.
      expect(manifest.runtimeDependencies, {
        'crypto': '^3.0.0',
        'uuid': '^4.0.0',
      });
      expect(manifest.runtimeDependencies.keys, isNot(contains('go_router')));
    });

    test('is deterministic — two reads are equal', () {
      final reader = ZfaPackageManifestReader(
        coreBarrelPath: barrel,
        coreVersion: '8.0.0-dev.1',
      );
      expect(reader.read(), reader.read());
    });

    test('the default core version is hosted dev.3', () {
      final manifest = ZfaPackageManifestReader(coreBarrelPath: barrel).read();
      expect(manifest.coreVersion, '8.0.0-dev.3');
      expect(manifest.coreVersion, isNot(contains('git')));
      expect(manifest.coreVersion, isNot(contains('path')));
    });
  });
}

void _write(Directory root, String rel, String content) {
  final file = File('${root.path}/$rel');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
