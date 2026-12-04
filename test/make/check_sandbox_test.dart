import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/check_sandbox.dart';

/// Gate 5 — the `--check` compile smoke (zuraffa_codegen#124, locked rule 4).
///
/// `--check` must never write into the project's `lib/`, yet the only honest
/// compile verdict is a real `dart analyze`. These pin the hermetic contract:
/// fail closed on an empty plan, explain a missing `package_config`, tear the
/// sandbox down unless asked to keep it, and surface analyzer output. The
/// analyzer itself is injected, so the suite stays fast.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zfa_check_sandbox_'));
  tearDown(() => temp.deleteSync(recursive: true));

  void writePackageConfig() {
    final config = File('${temp.path}/.dart_tool/package_config.json')
      ..createSync(recursive: true);
    config.writeAsStringSync('{"configVersion":2,"packages":[]}');
  }

  test('fails closed on an empty plan', () async {
    final outcome = await runCheckSandbox(
      root: temp.path,
      operations: const [],
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('nothing was planned'));
  });

  test('explains a missing package_config instead of guessing', () async {
    final outcome = await runCheckSandbox(
      root: temp.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'class A {}'),
      ],
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains('dart pub get'));
  });

  test('tears the sandbox down unless asked to keep it', () async {
    writePackageConfig();
    final outcome = await runCheckSandbox(
      root: temp.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'class A {}'),
      ],
      runner: (_, _) async => ProcessResult(0, 0, 'clean', ''),
    );
    expect(outcome.ok, isTrue);
    expect(outcome.sandboxPath, isNull);
    final sandboxRoot = Directory('${temp.path}/.dart_tool/zfa_check_sandbox');
    expect(
      sandboxRoot.existsSync() ? sandboxRoot.listSync() : const [],
      isEmpty,
    );
  });

  test('keeps the sandbox and reports its path when asked', () async {
    writePackageConfig();
    final outcome = await runCheckSandbox(
      root: temp.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'class A {}'),
      ],
      keepSandbox: true,
      runner: (_, _) async => ProcessResult(0, 0, 'clean', ''),
    );
    expect(outcome.ok, isTrue);
    final kept = outcome.sandboxPath;
    expect(kept, isNotNull);
    expect(Directory(kept!).existsSync(), isTrue);
  });

  test('surfaces analyzer output on failure', () async {
    writePackageConfig();
    final outcome = await runCheckSandbox(
      root: temp.path,
      operations: [
        FileOperation.create(path: 'lib/a.dart', content: 'class A { B b; }'),
      ],
      runner: (_, _) async =>
          ProcessResult(1, 1, '', "error - 'B' isn't a type"),
    );
    expect(outcome.ok, isFalse);
    expect(outcome.report, contains("'B' isn't a type"));
  });
}
