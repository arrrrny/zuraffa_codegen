// zci-manifest-check: ignore-file — golden test — feeds a v7 source carrying CancelToken to the migrate codemod to assert the v7→v8 rewrite
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/legacy_to_current_codemod.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the migrate codemod (issue #2099).
///
/// The migrate codemod rewrites a v7 source onto v8 through its real
/// `migrate` path. Two cases: a v7 source carrying `CancelToken` (happy —
/// actually rewritten) and a clean v8 file (edge — the pass-through, nothing
/// to change). The golden pins the migrated source text.
const _codemod = LegacyToCurrentCodemod();

LegacyToCurrentFileResult migrate(String source) =>
    _codemod.migrate(path: 'lib/app/download.dart', source: source);

void main() {
  test('happy path — a CancelToken source rewrites to CancellationToken', () {
    const source = '''
class Downloader {
  CancelToken? token;

  void start() {
    token = CancelToken();
    final child = token!.createChild();
    final reason = token!.cancelReason;
    child.cancel();
    print(reason);
  }
}
''';
    final output = migrate(source).output;
    recordGoldenSource(
      plugin: 'migrate',
      caseName: 'happy',
      emit: () => output,
    );
  });

  test('edge — a clean v8 file passes through unchanged', () {
    const source = '''
import 'package:zuraffa/zuraffa.dart';

final class Counter {
  int value = 0;
}
''';
    final output = migrate(source).output;
    recordGoldenSource(plugin: 'migrate', caseName: 'edge', emit: () => output);
  });
}
