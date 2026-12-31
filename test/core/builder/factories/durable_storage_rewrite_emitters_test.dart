import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('DurableStorageFactory rewrite emitters', () {
    test('emit the append, replay and rewrite path', () {
      final source = const DurableStorageFactory().emitJsonlDurableStorage();

      expect(source, contains('_apply'));
      expect(source, contains('_replay'));
      expect(source, contains('_rewrite'));
    });
  });

  // Issue #2281 regression: a crash-truncated trailing line that happens to
  // parse as valid JSON (e.g. `123`) must be discarded as a torn tail on
  // reopen, while a non-Map line before the last content line must still fail
  // closed with storage.corrupt_record. The driver runs the EMITTED jsonl
  // backend for real (materialized in a throwaway package), not a copy.
  group('issue #2281 replay torn-tail (runtime, emitted code)', () {
    late Directory sandbox;

    setUpAll(() async => sandbox = await _materializeJsonlSandbox());

    tearDownAll(() async {
      if (await sandbox.exists()) await sandbox.delete(recursive: true);
    });

    test('trailing 123 discarded as torn tail; mid-file 123 still corrupt_record', () async {
      final driver = File(
        p.join(sandbox.path, 'test', 'issue_2281_replay_test.dart'),
      );
      await driver.create(recursive: true);
      await driver.writeAsString(_issue2281DriverSource);
      final result = await Process.run(Platform.resolvedExecutable, <String>[
        'test',
        '--reporter=expanded',
        'test/issue_2281_replay_test.dart',
      ], workingDirectory: sandbox.path);
      expect(
        result.exitCode,
        0,
        reason:
            'issue #2281 driver failed — the unfixed emitter should fail here '
            '(a trailing 123 must not throw storage.corrupt_record):\n'
            'STDOUT:\n${result.stdout}\nSTDERR:\n${result.stderr}',
      );
    });
  });
}

/// Resolves [packageName]'s root from this package's resolved
/// `.dart_tool/package_config.json`, or null when it is not resolvable.
String? _resolvedPackageRoot(String packageName) {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is! Map || entry['name'] != packageName) continue;
    final rootUri = entry['rootUri'];
    if (rootUri is! String) continue;
    final dir = Directory.fromUri(Uri.parse(rootUri));
    return dir.existsSync() ? dir.path : null;
  }
  return null;
}

/// Materializes the emitted JSONL backend into a throwaway package that
/// resolves zuraffa_core/zorphy_annotation through path overrides, so the
/// driver executes the exact emitted code (never a copy or a stub).
Future<Directory> _materializeJsonlSandbox() async {
  final root = await Directory.systemTemp.createTemp('zfa_2281_');
  final lib = Directory(p.join(root.path, 'lib'))..createSync(recursive: true);
  await File(p.join(lib.path, 'jsonl_durable_storage.dart'))
      .writeAsString(const DurableStorageFactory().emitJsonlDurableStorage());

  final coreRoot = _resolvedPackageRoot('zuraffa_core');
  final annotationRoot = _resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null) {
    throw StateError('zuraffa_core not resolvable from package_config.json');
  }
  if (annotationRoot == null) {
    throw StateError(
      'zorphy_annotation not resolvable from package_config.json',
    );
  }

  await File(p.join(root.path, 'pubspec.yaml')).writeAsString(
    'name: zfa_2281_gate\n'
    'publish_to: none\n'
    'environment:\n'
    "  sdk: '>=3.9.0 <4.0.0'\n"
    'dependencies:\n'
    '  meta: any\n'
    '  sqlite3: ^3.0.0\n'
    '  test: any\n'
    '  zorphy: any\n'
    '  zorphy_annotation: any\n'
    '  zuraffa_core: any\n'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: $coreRoot\n'
    '  zorphy_annotation:\n'
    '    path: $annotationRoot\n',
  );

  final pubGet = await Process.run(Platform.resolvedExecutable, [
    'pub',
    'get',
  ], workingDirectory: root.path);
  if (pubGet.exitCode != 0) {
    throw StateError('dart pub get failed in the sandbox:\n${pubGet.stderr}');
  }
  return root;
}

/// The driver, run inside the sandbox against the EMITTED backend.
const String _issue2281DriverSource = r'''
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zfa_2281_gate/jsonl_durable_storage.dart';

/// Appends [rec] to a fresh store in [dir] and returns the single envelope
/// line the store wrote, so a test can embed a known-good line mid-file.
Future<String> _appendOneLine(
  Directory dir,
  String name,
  ZfaWalRecord rec,
) async {
  final file = File('${dir.path}/$name');
  final storage = await JsonlDurableStorage.open(file);
  await (storage as ZfaJournalStorage).append(rec);
  await storage.close();
  return (await file.readAsString()).trim();
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('zfa_2281_'));
  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('trailing valid-JSON non-Map line (123) is discarded as torn tail',
      () async {
    final store = File('${dir.path}/trailing.jsonl');
    final first = await JsonlDurableStorage.open(store);
    await (first as ZfaJournalStorage).append(
      ZfaWalRecord(
        sequence: 1,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-1',
        status: ZfaWalStatus.committed,
      ),
    );
    await first.close();

    // A crash-truncated tail that IS valid JSON but not an envelope object.
    await store.writeAsString('123\n', mode: FileMode.append);

    // Must reopen cleanly and replay the committed record (not corrupt).
    final reopened = await JsonlDurableStorage.open(store);
    final records = await (reopened as ZfaJournalStorage).readAll();
    expect(records.map((r) => r.sequence).toList(), <int>[1]);
    await reopened.close();

    // The tear must leave the file, so a later append does not land in it and
    // a subsequent reopen stays clean.
    final second = await JsonlDurableStorage.open(store);
    await (second as ZfaJournalStorage).append(
      ZfaWalRecord(
        sequence: 2,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-2',
        status: ZfaWalStatus.committed,
      ),
    );
    await second.close();
    final third = await JsonlDurableStorage.open(store);
    expect(
      (await (third as ZfaJournalStorage).readAll()).map((r) => r.sequence).toList(),
      <int>[1, 2],
    );
    await third.close();
  });

  test('mid-file valid-JSON non-Map line (123) still throws storage.corrupt_record',
      () async {
    final line1 = await _appendOneLine(
      dir,
      'a.jsonl',
      ZfaWalRecord(
        sequence: 1,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-1',
        status: ZfaWalStatus.committed,
      ),
    );
    final line2 = await _appendOneLine(
      dir,
      'b.jsonl',
      ZfaWalRecord(
        sequence: 2,
        intentName: 'CheckoutOrder',
        intentDigest: 'digest-2',
        status: ZfaWalStatus.committed,
      ),
    );
    final store = File('${dir.path}/mid.jsonl');
    await store.writeAsString('$line1\n123\n$line2\n');

    Object? caught;
    try {
      await JsonlDurableStorage.open(store);
    } catch (e) {
      caught = e;
    }
    expect(caught, isNotNull, reason: 'a mid-file non-Map line must throw');
    expect(
      (caught as dynamic).code,
      'storage.corrupt_record',
      reason: 'a mid-file non-Map line must still fail closed',
    );
  });
}
''';
