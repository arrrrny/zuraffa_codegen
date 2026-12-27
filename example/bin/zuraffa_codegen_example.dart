/// A runnable tour of the `zuraffa_codegen` public surface.
///
/// The generator's job is to turn `zuraffa_core` descriptors into Dart source.
/// This program exercises the one surface that does that without writing to a
/// project on disk — the symbol catalog ([ZfaCatalog]) — and prints exactly the
/// JSON `dart run zuraffa_codegen:zfa catalog --json` prints.
///
/// Every step also *checks* its result, so the program is a test as much as a
/// demo: it exits non-zero the moment the catalog stops behaving the way this
/// file claims.
///
///     cd example && dart pub get && dart run
library;

import 'dart:io';

import 'package:zuraffa_codegen/zuraffa_codegen.dart';

import 'scenarios/req_01_05.dart';
import 'scenarios/req_06_10.dart';
import 'scenarios/req_11_15.dart';
import 'scenarios/req_16_20.dart';
import 'scenarios/support.dart';

/// The entity this tour describes: the shape a `@ZorphyEntity` class resolves
/// to, with its principal key and fields.
// #region entity
final ZfaEntitySymbol _product = ZfaEntitySymbol.fromTrusted(
  name: 'Product',
  principalKey: 'id',
  fields: [
    ZfaFieldSymbol.fromTrusted(name: 'id', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'name', valueType: 'String'),
    ZfaFieldSymbol.fromTrusted(name: 'price', valueType: 'double'),
  ],
);
// #endregion entity

Future<void> main() async {
  // 1. The registry: every built-in emitter the generator ships with, with
  //    empty inputs. It fixes the contractIds and capabilities a consumer can
  //    rely on; the symbols come from the resolved input below.
  final registry = zfaDefaultRegistry();

  // 2. The symbols a build resolves for one entity and one typed route.
  // #region catalog
  final catalog = ZfaCatalog.fromSymbols(
    registry: registry,
    input: ZfaCatalogInput(
      entities: [_product],
      routes: [
        ZfaRouteSymbol.fromTrusted(
          className: 'ProductDetailView',
          path: '/products/:id',
        ),
      ],
    ),
  );
  // #endregion catalog

  // 3. The catalog is the discoverability surface an agent reads to learn what
  //    a build can emit — here, as indented JSON.
  stdout.writeln(catalog.toJsonString());

  final runner = ExampleRunner();
  await runner.runReq(
    'REQ-01',
    'Catalog, Registry & Version Constants',
    () => verifyReq01CatalogAndVersions(
      registry: registry,
      catalog: catalog,
      product: _product,
    ),
  );
  await runner.runReq(
    'REQ-02',
    'Plugin System, External Discovery & Conflicts',
    verifyReq02PluginsAndConflicts,
  );
  await runner.runReq(
    'REQ-03',
    'Pipeline, FS, Formatter & Transactions',
    verifyReq03PipelineAndTransactions,
  );
  await runner.runReq(
    'REQ-04',
    'UseCase AST & Durable Phase Emitters',
    verifyReq04UseCaseEmitters,
  );
  await runner.runReq(
    'REQ-05',
    'DI Bootstrap & Durable Storage Emitters',
    verifyReq05DiBootstrapAndStorage,
  );
  await runner.runReq(
    'REQ-06',
    'Route, VPC, UI Node, Skin, Theme, i18n & Semantics',
    verifyReq06RouteVpcSkinThemeI18n,
  );
  await runner.runReq(
    'REQ-07',
    'App Composition & Manifests',
    verifyReq07AppCompositionAndManifests,
  );
  await runner.runReq(
    'REQ-08',
    'Emitter Plugins — Domain, Data & Infra',
    () => verifyReq08DomainDataInfraPlugins(
      onWorkaround: (issueRef, summary) =>
          runner.recordWorkaround('REQ-08', issueRef, summary),
    ),
  );
  await runner.runReq(
    'REQ-09',
    'Emitter Plugins — UI, DI, Module, Package, Skin/Theme/TUI & DSL',
    verifyReq09UiDiModuleAndDsl,
  );
  await runner.runReq(
    'REQ-10',
    'DDA Scanner, Pipeline & Decorator Plugins',
    verifyReq10DdaScannerAndPlugins,
  );
  await runner.runReq(
    'REQ-11',
    'make Chain Engine & builder.dart',
    verifyReq11MakeAndBuilder,
  );
  await runner.runReq(
    'REQ-12',
    'Boundary Hygiene Auditor & Proof Chain',
    () => verifyReq12BoundaryAndProofChain(
      onWorkaround: (issueRef, summary) =>
          runner.recordWorkaround('REQ-12', issueRef, summary),
    ),
  );
  await runner.runReq(
    'REQ-13',
    'Self-Host Manifest, Verifier & Layer 3 Emitters',
    () => verifyReq13SelfHost(
      onWorkaround: (issueRef, summary) =>
          runner.recordWorkaround('REQ-13', issueRef, summary),
    ),
  );
  await runner.runReq(
    'REQ-14',
    'MCP Server & VM-Service X-Ray Bridge',
    verifyReq14McpAndXray,
  );
  await runner.runReq(
    'REQ-15',
    'Mutation Pairing Helpers',
    verifyReq15MutationPairing,
  );
  await runner.runReq(
    'REQ-16',
    'CLI Framework, Scaffolding, Staleness & Formatting',
    verifyReq16CliFrameworkAndScaffolding,
  );
  await runner.runReq(
    'REQ-17',
    'tdd_verify Library Barrels',
    verifyReq17TddVerifyLibrary,
  );
  await runner.runReq(
    'REQ-18',
    'Core CLI Subprocess Workflow',
    () => verifyReq18CoreCliSubprocess(catalog),
  );
  await runner.runReq(
    'REQ-19',
    'Audit, Proof, Self-Host, Plugin, MCP & Migrate CLIs',
    verifyReq19SecondaryCliSubcommands,
  );
  await runner.runReq(
    'REQ-20',
    'Standalone tdd_verify CLI Subprocess',
    verifyReq20StandaloneTddVerifyCli,
  );

  runner.printSummary(packageVersion, catalog.contractIds.length);
}
