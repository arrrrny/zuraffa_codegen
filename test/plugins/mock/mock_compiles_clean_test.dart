import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_script_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';

import '../../support/compiles_clean_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the mock emitter (AGENTS.md rule 15 / #589).
///
/// The per-plugin suite asserts substrings and golden bytes — what the emitter
/// *says*, never that a consumer can resolve it. This gate writes the emitter's
/// real output into a throwaway app package resolving the actual `zuraffa` /
/// `zuraffa_core` / `zorphy_annotation` line and runs
/// `dart analyze --fatal-infos` over it, so the `MockScenarioPolicy` switch,
/// the `Result<T, AppFailure>` factories, the `ZfaContext` probe and the
/// store-backed `Mock<Entity>DataSource` are proven against the kernel and the
/// app's own entity/service libraries instead of parsed or stubbed.
///
/// **Scope.** Both real outputs: the store-backed `Mock<Entity>DataSource`
/// (over `InMemoryZfaStore`, seeded from the generated `<Entity>MockData`) and
/// the `Mock<Capability>Provider`. The fixture carries the app-side files the
/// emitter assumes — the zorphy-generated `Product` entity (with its
/// `ProductMockData` shared part and `Product.descriptor`) and the real
/// `lib/src/domain/services/pricing_service.dart` the provider implements —
/// and analyzes the emitted bytes verbatim. No stub is appended to the emitted
/// copy: a missing service import or a nonexistent `ZfaBackend` fails here,
/// not as a substring nobody checked (zuraffa_codegen#2206).
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_mock_compiles_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted data source and provider compile against the real app line', () async {
    final zuraffaRoot = resolvedPackageRoot('zuraffa');
    final coreRoot = zuraffaCorePackageRoot();
    final zorphyRoot = resolvedPackageRoot('zorphy');
    final annotationRoot = resolvedPackageRoot('zorphy_annotation');
    if (zuraffaRoot == null ||
        coreRoot == null ||
        zorphyRoot == null ||
        annotationRoot == null) {
      markTestSkipped(
        'zuraffa / zuraffa_core / zorphy roots not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved line',
      );
      return;
    }

    // The app-side files the emitter assumes, copied from the repository's
    // zorphy-generated fixture (AGENTS.md rule 12 — never hand-written).
    const entityFixture =
        'test/plugins/repository/fixtures/store_product/entity';
    String entityFile(String name) =>
        File('$entityFixture/$name').readAsStringSync();

    final plan = await MockPlugin(
      entities: [
        EntityDescriptor(name: 'Product', principalKey: 'id', fields: const []),
      ],
      capabilities: ['Pricing'],
    ).plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));

    final dataSource = plan.operations.firstWhere(
      (o) => o.path.endsWith('mock_product_data_source.dart'),
    );
    final provider = plan.operations.firstWhere(
      (o) => o.path.endsWith('mock_pricing_provider.dart'),
    );

    final files = <String, String>{
      'pubspec.yaml':
          '''
name: zcg_mock_compiles
publish_to: none
environment:
  sdk: ^3.14.0
dependencies:
  zorphy: ^3.6.0
  zorphy_annotation: ^3.6.0
  zuraffa: any
  zuraffa_core: any
dependency_overrides:
  zuraffa:
    path: ${zuraffaRoot.path}
  zuraffa_core:
    path: ${coreRoot.path}
  zorphy:
    path: ${zorphyRoot.path}
  zorphy_annotation:
    path: ${annotationRoot.path}
''',
      // The app's entity library: Product, its generated ProductMockData
      // (shared part) and Product.descriptor, all in this one library.
      'lib/src/domain/entities/product/product.dart': entityFile(
        'product.dart',
      ),
      'lib/src/domain/entities/product/product.zorphy.dart': entityFile(
        'product.zorphy.dart',
      ),
      // The real capability service the provider implements — app-side, not a
      // stub appended to the emitted bytes. The contract the emitter's
      // `implements` + `asService` rely on (emitter_support.dart); the helper
      // methods stay provider-side and are analyzed as emitted.
      'lib/src/domain/services/pricing_service.dart':
          '/// The Pricing capability contract the mock provider implements.\n'
          'abstract interface class PricingService {\n'
          '  PricingService asService();\n'
          '}\n',
      // The emitted bytes verbatim, complete with their real relative imports.
      provider.path: provider.content!,
      dataSource.path: dataSource.content!,
    };

    final report =
        await PooledCompilesCleanGate(
          processes: const LocalZfaProcessManager(),
          workspace: temp,
          concurrency: 1,
        ).run([
          CompilesCleanFixture(name: 'mock_entity_and_provider', files: files),
        ]);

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

  test('the port fake and its driver compile against the resolved line', () async {
    // The self-contained fixture: one port declaration, the emitted fake and
    // the emitted driver. Nothing is hand-declared for the fake's own types, so
    // a missing import or a wrong signature fails here, not only as a substring
    // assertion.
    final zuraffaRoot = resolvedPackageRoot('zuraffa');
    final coreRoot = zuraffaCorePackageRoot();
    if (zuraffaRoot == null || coreRoot == null) {
      markTestSkipped(
        'zuraffa or zuraffa_core package root not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved line',
      );
      return;
    }

    const port = PortSpec(
      name: 'HttpTransport',
      libraryUri: 'package:zcg_mock_compiles/src/ports/http_transport.dart',
      imports: {
        'Result': SpecUrls.zuraffaCore,
        'AppFailure': SpecUrls.zuraffaCore,
        'ZfaContext': SpecUrls.zuraffaCore,
      },
      members: [
        PortMemberSpec(
          name: 'capabilities',
          kind: PortMemberKind.getter,
          returnType: 'Set<HttpCapability>',
        ),
        PortMemberSpec(
          name: 'send',
          kind: PortMemberKind.method,
          returnType: 'Future<Result<HttpTransportResponse, AppFailure>>',
          parameters: [
            PortParameterSpec(
              name: 'request',
              type: 'HttpTransportRequest',
              named: false,
              required: true,
            ),
            PortParameterSpec(
              name: 'context',
              type: 'ZfaContext',
              named: true,
              required: true,
            ),
          ],
        ),
        PortMemberSpec(
          name: 'label',
          kind: PortMemberKind.method,
          returnType: 'String',
        ),
      ],
    );
    const emitter = FakePortEmitter(port: port);

    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_mock_compiles\n'
          'environment:\n'
          '  sdk: ^3.14.0\n'
          'dependencies:\n'
          '  zuraffa:\n'
          '    path: ${zuraffaRoot.path}\n',
      'lib/src/ports/http_transport.dart': '''
import 'package:zuraffa_core/zuraffa_core.dart';

enum HttpCapability { cookies }

final class HttpTransportRequest {
  const HttpTransportRequest(this.uri);
  final Uri uri;
}

final class HttpTransportResponse {
  const HttpTransportResponse(this.statusCode);
  final int statusCode;
}

abstract interface class HttpTransport {
  Set<HttpCapability> get capabilities;

  Future<Result<HttpTransportResponse, AppFailure>> send(
    HttpTransportRequest request, {
    required ZfaContext context,
  });

  String label();
}
''',
      emitter.fakePath: CodeBuilderFactory.emit(emitter.fakeLibrary()),
      MockScriptEmitter.path: CodeBuilderFactory.emit(
        MockScriptEmitter.driverLibrary(),
      ),
    };

    final report = await PooledCompilesCleanGate(
      processes: const LocalZfaProcessManager(),
      workspace: temp,
      concurrency: 1,
    ).run([CompilesCleanFixture(name: 'mock_port_fake', files: files)]);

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
