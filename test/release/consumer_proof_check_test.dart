import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/zfa_executable.dart';

/// Acceptance follow-up for PR #2692 (issue #2695): the fixed `zuraffa_codegen`
/// — the #2692 ambiguous-`Field` qualification — must pass `zfa proof check`
/// on a consumer workspace that resolves `zuraffa_core` on the 75/76 graph,
/// and that consumer must analyze clean under the fixed generator.
///
/// PR #2692 evidenced the consumer analyzing clean under the dev.75/76 graph
/// but never ran `zfa proof check` on it, and never showed the global
/// activation resolving. This test pins the proof-check half durably: a real
/// consumer package (`zuraffa_codegen` path = this checkout, the fixed build +
/// `zuraffa_core ^8.0.0-dev.72`, which resolves to the 75/76 graph) is
/// resolved with `dart pub get`, analyzed clean, and checked with the compiled
/// fixed `zfa` — the same binary a consumer activates — proving it passes.
///
/// The proof runs through the compiled CLI (`ZfaExecutable`), never a JIT
/// child and never a global activation (host state no CI job may touch, per
/// the README's illustrative-transcript rule).
void main() {
  late Directory scratch;
  late String repoRoot;
  late String zfaBin;

  setUpAll(() async {
    // The repo root (CWD under `dart test`) anchors both the compiled CLI and
    // the consumer's `zuraffa_codegen` path dependency — the fixed build.
    repoRoot = p.current;
    final zfaEntry = p.absolute(p.join(repoRoot, 'bin/zfa.dart'));
    zfaBin = await ZfaExecutable.ensureCompiled(
      zfaEntry,
      sourceRoot: repoRoot,
      compileTimeout: const Duration(minutes: 8),
    );
  });

  setUp(() {
    scratch = Directory.systemTemp.createTempSync('zfa_consumer_proof_');
  });

  tearDown(() {
    if (scratch.existsSync()) scratch.deleteSync(recursive: true);
  });

  test('fixed zuraffa_codegen passes zfa proof check on a 75/76 consumer workspace', () async {
    final consumer = p.join(scratch.path, 'consumer');
    _writeConsumer(consumer, repoRoot);
    _pubGet(consumer);

    // The consumer builds the fixed zuraffa_codegen (path) against the
    // 75/76 zuraffa_core graph and analyzes clean — PR #2692's item 1
    // shape, reasserted here so the proof runs on the same graph.
    final analyze = _run(['analyze', '--fatal-warnings'], consumer);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the consumer does not analyze clean under the fixed codegen '
          'and the 75/76 core graph:\n${analyze.stdout}\n${analyze.stderr}',
    );

    // The missing acceptance item: the fixed generator passes proof check
    // on that consumer workspace (0 errors / 0 warnings).
    final proof = _run(
      ['proof', 'check', '-C', consumer],
      consumer,
      zfa: zfaBin,
    );
    expect(
      proof.exitCode,
      0,
      reason:
          'the fixed zuraffa_codegen must pass zfa proof check on the '
          '75/76 consumer:\n${proof.stdout}\n${proof.stderr}',
    );
    expect(proof.stdout, contains('PASS: zfa proof check'));
    expect(proof.stdout, contains('0 error(s), 0 warning(s)'));
  }, timeout: const Timeout(Duration(minutes: 10)));
}

/// Writes a minimal, proof-check-clean consumer package that depends on the
/// fixed `zuraffa_codegen` (path = [repoRoot]) and on `zuraffa_core
/// ^8.0.0-dev.72` — the constraint that resolves to the 75/76 graph where the
/// ambiguous-`Field` bug lived.
void _writeConsumer(String consumer, String repoRoot) {
  Directory(consumer).createSync(recursive: true);
  File(p.join(consumer, 'pubspec.yaml')).writeAsStringSync('''
name: consumer_app
publish_to: none
environment:
  sdk: ^3.14.0
dependencies:
  zuraffa_codegen:
    path: $repoRoot
  zuraffa_core: ^8.0.0-dev.72
''');

  final product = File(p.join(consumer, 'lib/src/domain/product/product.dart'));
  product.parent.createSync(recursive: true);
  product.writeAsStringSync('''
/// A product the consumer stores.
final class Product {
  const Product(this.id, this.name);
  final String id;
  final String name;
}
''');

  final repository = File(
    p.join(consumer, 'lib/src/domain/repositories/product_repository.dart'),
  );
  repository.parent.createSync(recursive: true);
  repository.writeAsStringSync('''
import 'package:zuraffa_core/zuraffa_core.dart';

import '../product/product.dart';

/// Reads [Product] records by id.
abstract interface class ProductRepository {
  /// Fetches the product with [id], or a failure when absent.
  Future<Result<Product, AppFailure>> fetch(String id, ZfaContext context);
}
''');
}

void _pubGet(String consumer) {
  final result = _run(['pub', 'get'], consumer);
  expect(
    result.exitCode,
    0,
    reason:
        'dart pub get failed in the consumer:\n${result.stdout}'
        '\n${result.stderr}',
  );
}

/// Runs [args] in [cwd]; when [zfa] is given it runs that compiled binary
/// with [args], otherwise the local `dart` executable with [args].
ProcessResult _run(List<String> args, String cwd, {String? zfa}) {
  final env = <String, String>{
    if (Platform.environment['PUB_CACHE'] case final String cache)
      if (cache.isNotEmpty) 'PUB_CACHE': cache,
  };
  return Process.runSync(
    zfa ?? Platform.resolvedExecutable,
    args,
    workingDirectory: cwd,
    environment: env,
  );
}
