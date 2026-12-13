import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the mock emitter (AGENTS.md rule 15 / #589).
///
/// The per-plugin suite asserts substrings and golden bytes — what the emitter
/// *says*, never that a consumer can resolve it. This gate writes the emitted
/// `Mock<Capability>Provider` into a real package resolving the actual
/// `zuraffa` / `zuraffa_core` line and runs `dart analyze --fatal-infos` over
/// it, so the `MockScenarioPolicy` switch, the `Result<T, AppFailure>`
/// factories and the `ZfaContext` probe are proven against the kernel instead
/// of parsed.
///
/// **Scope.** The provider only. The store-backed `Mock<Entity>DataSource`
/// names `<Entity>MockData`, a zorphy-generated sibling that is not standalone
/// resolvable here; its bytes stay pinned by the plugin suite's golden.
///
/// The `<Capability>Service` contract is the app-generated interface the
/// provider implements. The gate appends the smallest stand-in declaration to
/// the analyzed copy: the emitter's own bytes are analyzed verbatim, and the
/// stand-in is the app side the emitter assumes rather than emits.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_mock_compiles_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the mock provider compiles against the resolved line', () async {
    final zuraffaRoot = resolvedPackageRoot('zuraffa');
    final coreRoot = zuraffaCorePackageRoot();
    if (zuraffaRoot == null || coreRoot == null) {
      markTestSkipped(
        'zuraffa or zuraffa_core package root not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved line',
      );
      return;
    }

    final plan = await MockPlugin(
      entities: const [],
      capabilities: ['Pricing'],
    ).plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));
    final provider = plan.operations.single;
    final providerPath = provider.path;

    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_mock_compiles\n'
          'environment:\n'
          '  sdk: ^3.14.0\n'
          'dependencies:\n'
          '  zuraffa:\n'
          '    path: ${zuraffaRoot.path}\n',
      providerPath:
          '${provider.content!}\n'
          'abstract interface class PricingService {}\n',
    };

    final report = await PooledCompilesCleanGate(
      processes: const LocalZfaProcessManager(),
      workspace: temp,
      concurrency: 1,
    ).run([CompilesCleanFixture(name: 'mock_provider', files: files)]);

    final outcome = report.outcomes.single;
    expect(
      outcome.pubGet?.exitCode,
      0,
      reason: 'dart pub get failed:\n${outcome.pubGet?.stderr}',
    );
    expect(
      outcome.analyze?.exitCode,
      0,
      reason: 'emitted output does not compile:\n${outcome.analyze?.stdout}',
    );
    expect(report.passed, isTrue, reason: report.describe());
  });
}
