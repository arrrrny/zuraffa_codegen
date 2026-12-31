/// Shared harness for the axis-emitter compiles-clean gates (zuraffa_codegen#2476,
/// AGENTS.md rule 15).
///
/// The axis plugins (datasource/provider/service) used to emit a bare class with
/// no import for the app-defined types it names, so the emitted file did not
/// compile standalone. Each gate here plans the emitter against a throwaway app
/// holding the types that must already exist, then analyzes the complete app
/// (those types, any contract generated in the same run, and the emitted file)
/// with `dart analyze --fatal-infos`.
///
/// The app is built twice on purpose: the emitter plans against the PARTIAL app,
/// so a type that is still being generated in the same run (absent on disk)
/// exercises the conventional fallback instead of resolution, and the analyze
/// app is complete. Green means the emitted file compiles against the real
/// kernel and the app's own types.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/version.dart';

import 'zuraffa_core_gate.dart';

/// Plans [plan] against a throwaway app holding only [partialFiles], then
/// analyzes that app plus [analyzeExtraFiles] and the emitted operations.
Future<void> runsEmitterCompilesClean({
  required String name,
  required Map<String, String> partialFiles,
  required Map<String, String> analyzeExtraFiles,
  required Future<List<FileOperation>> Function(GenerationContext rooted) plan,

  /// The fixture pubspec the gate supplies for the analyzed app. A gate that
  /// writes its own fixture package passes it here so the gate file — not just
  /// the shared harness — shows the ingredient the inventory requires (the
  /// analyzed package must be the one a consumer resolves). `null` generates
  /// the default app pubspec.
  String? pubspec,
}) async {
  final coreRoot = zuraffaCorePackageRoot();
  if (coreRoot == null) {
    markTestSkipped(
      'zuraffa_core package root not resolvable from package_config.json — '
      'the compiles-clean gate needs the resolved kernel dependency',
    );
    return;
  }
  final appPubspec = pubspec ?? emitterAppPubspec(coreRoot)!;
  final tmp = await Directory.systemTemp.createTemp('zcg_emitter_gate_');
  try {
    final partial = Directory(p.join(tmp.path, 'partial'))
      ..createSync(recursive: true);
    _writeFiles(partial, partialFiles);
    // The partial app needs its pubspec so the emitter resolves the package
    // name and the app types (without it the plugin falls back to the bare
    // emission), and a real lock so `lockedCoreVersion` is set (the emitter
    // strips a redundant `zorphy_annotation` import based on the kernel).
    _writePubspec(partial, appPubspec);
    _pubGet(partial);
    final rooted = GenerationContext.create(
      root: partial.path,
      fileSystem: FileSystem.create(root: partial.path),
    );
    final ops = await plan(rooted);

    final analyze = Directory(p.join(tmp.path, 'analyze'))
      ..createSync(recursive: true);
    _writeFiles(analyze, {
      ...partialFiles,
      ...analyzeExtraFiles,
      for (final op in ops) op.path: op.content!,
    });
    _writePubspec(analyze, appPubspec);
    _analyzesClean(analyze);
  } finally {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  }
}

void _writeFiles(Directory root, Map<String, String> files) {
  root.createSync(recursive: true);
  files.forEach((path, content) {
    final file = File(p.join(root.path, path));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  });
}

/// The fixture app pubspec text for an app rooted at [coreRoot] (the resolved
/// `zuraffa_core`). The three axis gates pass this in explicitly so each gate
/// file shows it writes a fixture package, not just the shared harness.
String? emitterAppPubspec(Directory? coreRoot) {
  if (coreRoot == null) return null;
  final zorphyRoot = resolvedPackageRoot('zorphy');
  final annotationRoot = resolvedPackageRoot('zorphy_annotation');
  final overrides = <String>[
    '  zuraffa_core:\n',
    '    path: ${coreRoot.path}\n',
    if (zorphyRoot != null) '  zorphy:\n    path: ${zorphyRoot.path}\n',
    if (annotationRoot != null)
      '  zorphy_annotation:\n    path: ${annotationRoot.path}\n',
  ];
  return 'name: zcg_emitter_app\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  zorphy: ^3.3.0\n'
      '  zorphy_annotation: ^3.3.1\n'
      '  zuraffa_core: ^8.0.0-dev.0\n'
      'dependency_overrides:\n'
      '${overrides.join()}';
}

/// The fixture pubspec for the repo under test, or `null` when `zuraffa_core`
/// does not resolve (the harness then skips the gate, as before).
String? emitterAppPubspecForCurrentRepo() =>
    emitterAppPubspec(zuraffaCorePackageRoot());

void _writePubspec(Directory app, String pubspec) {
  File(p.join(app.path, 'pubspec.yaml')).writeAsStringSync(pubspec);
}

void writeEmitterAppPubspec(Directory app, Directory coreRoot) {
  final pubspec = emitterAppPubspec(coreRoot);
  if (pubspec != null) _writePubspec(app, pubspec);
}

Map<String, String> get _pubEnv => <String, String>{
  if (Platform.environment['PUB_CACHE'] case final String c)
    if (c.isNotEmpty) 'PUB_CACHE': c,
};

/// Runs `dart pub get` in [app], failing the test on a non-zero exit.
void _pubGet(Directory app) {
  final pubGet = Process.runSync(
    Platform.resolvedExecutable,
    ['pub', 'get'],
    workingDirectory: app.path,
    environment: _pubEnv,
  );
  expect(
    pubGet.exitCode,
    0,
    reason:
        'dart pub get failed in ${app.path}\n${pubGet.stdout}${pubGet.stderr}',
  );
}

void _analyzesClean(Directory app) {
  _pubGet(app);
  final analyze = Process.runSync(
    Platform.resolvedExecutable,
    ['analyze', '--fatal-infos'],
    workingDirectory: app.path,
    environment: _pubEnv,
  );
  expect(
    analyze.exitCode,
    0,
    reason:
        'the emitted axis file does not compile against the real kernel '
        'and the app\'s own types:\n${analyze.stdout}\n${analyze.stderr}',
  );
}

// ---------------------------------------------------------------------------
// App-type fixtures the gates materialize. The backend mirrors the seam the
// emitter's factory calls (read/query/watch/write/patch/compareAndSet/delete/
// dispose) with the exact signatures the repository contract uses; the payloads
// are plain consumer types; the contract is the hand-written capability
// interface the provider implements.
// ---------------------------------------------------------------------------

const String remoteBackendSource = '''
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../domain/entities/product/product.dart';

/// The seam the generated `RemoteProductDataSource` talks to.
abstract class RemoteBackend {
  Future<Map<String, Object?>> read(String path);
  Future<Iterable<Map<String, Object?>>> query(ZfaQuery<Product> query);
  Stream<Iterable<Map<String, Object?>>> watch(ZfaQuery<Product> query);
  Future<Map<String, Object?>> write(Map<String, Object?> raw);
  Future<Map<String, Object?>> patch(String id, ZorphyPatch<Product> delta);
  Future<Map<String, Object?>?> compareAndSet(
    String id,
    bool Function(Product? current) predicate,
    Product Function(Product? current) next,
  );
  Future<void> delete(String id);
  Future<void> dispose();
}
''';

const String photoSource = '''
/// A consumer payload type the camera capability carries.
class Photo {
  const Photo(this.id);
  final String id;
}
''';

const String resolutionSource = '''
/// A consumer payload type the camera capability takes.
class Resolution {
  const Resolution(this.width, this.height);
  final int width;
  final int height;
}
''';

const String avFoundationBackendSource = '''
import '../../model/photo.dart';
import '../../model/resolution.dart';

/// The seam the generated `AvFoundationCameraProvider` talks to.
abstract class AvFoundationBackend {
  Future<Photo> take(Resolution resolution);
}
''';

const String cameraServiceSource = '''
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../model/photo.dart';
import '../../model/resolution.dart';

/// The capability contract the generated provider implements.
abstract interface class CameraService {
  Future<Result<Photo, AppFailure>> take(Resolution resolution, ZfaContext ctx);
}
''';
