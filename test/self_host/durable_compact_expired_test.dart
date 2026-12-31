import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

import '../support/zuraffa_core_gate.dart';

/// Regression gate for issue #2610.
///
/// The zuraffa_codegen durable-facet emitter must emit a
/// `ZfaIdempotencyStorage.compactExpired` that KEEPS committed records with a
/// null `completedAtMillis` (jsonl parity) and drops only committed records
/// with a non-null `completedAtMillis` strictly before `beforeMillis`, and it
/// must emit the #680 parked-refusal guards in `tryAcquire`. Both the emitted
/// SQLite and JSONL facades are emitted with the current emitter into sandboxes
/// and run against real storage (sqlite3 / a JSONL file), so a regression in
/// the emitted compactExpired is caught by behaviour, not by source grepping.
///
/// Red before the fix: the buggy emitter's `compactExpired` adds `IS NULL OR`
/// (SQL) / `== null ||` (JSONL) to the doomed filter and over-ejects the
/// null-completedAt committed record (removed == 2 instead of 1).
void main() {
  test(
    'emitted SQLite durable facade: compactExpired keeps null-completedAt '
    'committed records and tryAcquire enforces the #680 guards (issue #2610)',
    timeout: const Timeout(Duration(minutes: 10)),
    () => _runEmittedFacade(
      emitFiles: DurableStorageFactory().emitSqliteDurableStorageFiles,
      driverFile: 'test/self_host/compact_expired_driver.dart.txt',
      passMarker: 'REGRESSION PASS',
      facadeLabel: 'SQLite',
    ),
  );

  test(
    'emitted JSONL durable facade: compactExpired keeps null-completedAt '
    'committed records (jsonl parity, issue #2610)',
    timeout: const Timeout(Duration(minutes: 10)),
    () => _runEmittedFacade(
      emitFiles: DurableStorageFactory().emitJsonlDurableStorageFiles,
      driverFile: 'test/self_host/compact_expired_jsonl_driver.dart.txt',
      passMarker: 'JSONL REGRESSION PASS',
      facadeLabel: 'JSONL',
    ),
  );
}

/// Emits the chosen backend's durable facade with the current emitter into a
/// sandbox, runs [driverFile] against real storage, and requires the driver to
/// report [passMarker] and exit 0.
Future<void> _runEmittedFacade({
  required Map<String, String> Function() emitFiles,
  required String driverFile,
  required String passMarker,
  required String facadeLabel,
}) async {
  final coreRoot = resolvedPackageRoot('zuraffa_core');
  final annotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null || annotationRoot == null) {
    fail(
      'zuraffa_core / zorphy_annotation not resolvable from package_config.json',
    );
  }
  final temp = await Directory.systemTemp.createTemp('zcg_regen_');
  addTearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  // Emit the real facade with the current emitter (flat sandbox layout, as the
  // budget harness does) so the emitted bytes are what runs.
  for (final entry in emitFiles().entries) {
    final file = File(p.join(temp.path, 'lib', entry.key));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(entry.value);
  }

  File(p.join(temp.path, 'bin', 'main.dart'))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(File(driverFile).readAsStringSync());
  await File(p.join(temp.path, 'pubspec.yaml')).writeAsString(
    'name: zcg_durable_regen\n'
    'publish_to: none\n'
    'environment:\n'
    "  sdk: '>=3.9.0 <4.0.0'\n"
    'dependencies:\n'
    '  sqlite3: ^3.0.0\n'
    '  test: any\n'
    '  zorphy_annotation: any\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n'
    '  zorphy_annotation:\n'
    '    path: ${annotationRoot.path}\n',
  );

  final pubCache = Platform.environment['PUB_CACHE'];
  final get = await Process.run(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: temp.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

  final run = await Process.run(Platform.resolvedExecutable, <String>[
    'run',
    'bin/main.dart',
  ], workingDirectory: temp.path);
  stdout.writeln(run.stdout);
  if (run.exitCode != 0) {
    fail(
      'the emitted $facadeLabel durable facade failed the #2610 regression: '
      'exit ${run.exitCode}\nSTDERR:\n${run.stderr}',
    );
  }
  expect(run.stdout, contains(passMarker));
}
