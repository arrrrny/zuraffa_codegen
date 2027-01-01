/// The consumer-app bootstrap-axis factory (action plan 1, #106).
///
/// [DiBootstrapFactory] emits `ZuraffaBootstrap` — the composition root a
/// durable application starts from — as pure `code_builder` output. It wires:
///
///  * single-owner durable storage (`JsonlDurableStorage` /
///    `SqliteDurableStorage`, or core's in-memory doubles) through an
///    exhaustive `switch` over the sealed `ZfaPersistenceDescriptor`
///    (#76 rows 6 and 8);
///  * `ZfaTaskRegistry` + `ZfaTaskRunner` with a startup completeness
///    verification and a `resumeAll` recovery sweep (#79);
///  * `ZfaIdempotencyStore.compactOlderThan(...)` TTL cleanup;
///  * `ZfaIntentRegistry` + `ZfaWalJournal` + `ZfaSupervisor.recover(...)`
///    crash-safe WAL replay.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`),
/// byte-deterministic, and rejects an `*Impl` name with an [ArgumentError].
library;

import 'package:code_builder/code_builder.dart' hide Field;
import 'package:code_builder/code_builder.dart' as cb;
import 'package:dart_style/dart_style.dart';
import 'package:meta/meta.dart';
import 'package:zuraffa_core/zuraffa_core.dart' as zc;
// `zuraffa_core` re-exports zorphy_annotation's `Field` unqualified from
// dev.75 (#881), which collides with code_builder's builder `Field`
// (#1746/#2691); this library builds with code_builder.Field, referenced as
// cb.Field, so the bare name never resolves ambiguously.
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../ast/emission_helpers.dart';
import '../../../version.dart';
import '../../transaction/file_operation.dart';
import '../code_builder_factory.dart';

// Prefixed: the spec's own `useCaseClassName` getter would shadow the
// same-named rule function inside this library.
import '../shared/kernel_barrels.dart';
import '../shared/naming.dart' as naming;
import 'di_bootstrap_specs.dart';
import 'durable_storage_factory.dart';

export 'bootstrap_ast_emitter.dart';
export 'bootstrap_specs.dart';
export 'di_bootstrap_specs.dart';

part 'di_bootstrap_core_emitters.dart';
part 'di_bootstrap_core_emitters_builders.dart';
part 'di_bootstrap_lifecycle_emitters.dart';
part 'di_bootstrap_run_emitters.dart';
part 'di_bootstrap_run_tails.dart';
part 'di_bootstrap_runtime_emitters.dart';
part 'di_bootstrap_runtime_tails.dart';
part 'di_bootstrap_container_emitters.dart';
part 'di_bootstrap_container_emitters_helpers.dart';
part 'di_bootstrap_core_target.dart';

/// The two DI & bootstrap artifacts the package emitter plans.
enum DiArtifact {
  /// Typed service locator container.
  zfaContainer,

  /// Application bootstrap & lifecycle supervisor.
  zuraffaBootstrap,
}

/// The derived names a [DurableUseCaseBindingSpec] carries.
extension DurableUseCaseBindingNames on DurableUseCaseBindingSpec {
  /// The emitted class name: [useCaseName] with exactly one `UseCase` suffix.
  ///
  /// Shares the `naming.dart` rule (`useCaseClassName`) with the plugin
  /// and the `code_builder` factory, so a binding built from either spelling
  /// names the class the use-case library declares (zuraffa_codegen#171).
  String get useCaseClassName => naming.useCaseClassName(useCaseName);

  /// `register<taskName>DurableTask`, the helper the emitter declares.
  String get registerFunctionName =>
      'register${naming.useCaseTaskName(useCaseName)}DurableTask';

  /// The durable task name the registry hydrates by: [useCaseName] without its
  /// `UseCase` suffix, matching the `taskName` the generated use case declares.
  String get taskName => naming.useCaseTaskName(useCaseName);
}

/// Specification for the `ZuraffaBootstrap` this factory produces.
@immutable
final class DiBootstrapSpec {
  /// Creates a bootstrap spec.
  const DiBootstrapSpec({
    this.className = 'ZuraffaBootstrap',
    this.jsonlStorageImport = 'jsonl_durable_storage.dart',
    this.sqliteStorageImport = 'sqlite_durable_storage.dart',
    this.durableUseCases = const <DurableUseCaseBindingSpec>[],
    this.supervisedIntents = const <SupervisedIntentBindingSpec>[],
    this.reactions = const <ReactionBindingSpec>[],
    this.externalDependencies = const <String, String>{},
    this.extraImports = const <String>[],
    this.defaultIdempotencyTtl = const Duration(hours: 24),
    this.singletonPolicy = const zc.ZfaSingletonPolicy.eager(),
    this.recoveryPolicy = const zc.ZfaRecoveryPolicy.recoverOnStartup(),
    this.includeContainer = true,
    this.containerImport = 'zfa_container.dart',
    this.processOwnerImport = 'package:zuraffa/zuraffa.dart',
    this.durableBackends = DurableStorageBackend.all,
  });

  /// The emitted class name; a PascalCase identifier without `Impl`.
  final String className;

  /// The import declaring `JsonlDurableStorage`.
  final String jsonlStorageImport;

  /// The import declaring `SqliteDurableStorage`.
  final String sqliteStorageImport;

  /// The durable storage backends this bootstrap ships (zuraffa_codegen#619).
  ///
  /// The exhaustive `switch (persistence)` over the kernel's sealed
  /// `ZfaPersistenceDescriptor` always names every leaf, but a backend outside
  /// this set has no emitted storage class: its arm throws a typed
  /// `AppFailure.storage` with an actionable `--> fix:` instead of naming a
  /// class the facade does not carry. Defaulting to every backend keeps the
  /// full-facade emission byte-identical.
  final Set<DurableStorageBackend> durableBackends;

  /// Whether the JSON-lines durable storage is part of this bootstrap.
  bool get emitsJsonlStorage =>
      durableBackends.contains(DurableStorageBackend.jsonl);

  /// Whether the sqlite durable storage is part of this bootstrap.
  bool get emitsSqliteStorage =>
      durableBackends.contains(DurableStorageBackend.sqlite);

  /// The durable use cases to instantiate, register and expose.
  final List<DurableUseCaseBindingSpec> durableUseCases;

  /// The supervised intents to bind to the supervisor.
  final List<SupervisedIntentBindingSpec> supervisedIntents;

  /// The reactions to register on the bootstrap's reaction bus.
  final List<ReactionBindingSpec> reactions;

  /// Required named `initialize` parameters, keyed by name and valued by
  /// the parameter's type. They are the external dependencies the use case
  /// constructor arguments and the app reference.
  final Map<String, String> externalDependencies;

  /// Extra URIs the emitted library imports.
  final List<String> extraImports;

  /// The default TTL committed idempotency records are compacted after.
  final Duration defaultIdempotencyTtl;

  /// The singleton policy the emitted `run` defaults to (ZFC-D1).
  ///
  /// A policy value, never a behavioural `bool`: the emitted `switch` over it
  /// is exhaustive, so a third policy cannot be added without revisiting the
  /// composition root.
  final zc.ZfaSingletonPolicy singletonPolicy;

  /// The recovery policy the emitted `run` defaults to (ZFC-D1).
  final zc.ZfaRecoveryPolicy recoveryPolicy;

  /// Whether the emitted bootstrap library declares [ZfaContainer] itself.
  ///
  /// The package emitter writes the container as its own artifact and imports
  /// it, so it sets this to `false`; an application receives one bootstrap
  /// library and points [containerImport] at the kernel barrel instead, so
  /// the bootstrap and its generated DI registrations share ONE
  /// [ZfaContainer] type.
  final bool includeContainer;

  /// The import declaring [ZfaContainer] when [includeContainer] is `false`.
  ///
  /// Defaults to the sibling `zfa_container.dart` artifact the package
  /// emitter writes. A consumer app points it at the kernel barrel
  /// (`package:zuraffa/zuraffa.dart`) so `bootstrap.container` is the same
  /// type a generated registration takes (arrrrny/zuraffa#2437).
  final String containerImport;

  /// The import declaring `ProcessIdempotencyOwnerProvider`.
  ///
  /// The bootstrap leases durable work under this generated capability's
  /// identity (#877), so the import is part of the emission: a consumer
  /// application names the facade barrel it already depends on, and the
  /// package emitter names the sibling artifact it writes into the same
  /// package.
  final String processOwnerImport;

  /// This spec with the named fields replaced.
  ///
  /// It is the spec's ONE field-propagation site: every derived spec goes
  /// through it, so a field added to this class is added here once instead of
  /// in each derived-spec method that would otherwise silently drop it.
  DiBootstrapSpec copyWith({
    String? className,
    String? jsonlStorageImport,
    String? sqliteStorageImport,
    List<DurableUseCaseBindingSpec>? durableUseCases,
    List<SupervisedIntentBindingSpec>? supervisedIntents,
    List<ReactionBindingSpec>? reactions,
    Map<String, String>? externalDependencies,
    List<String>? extraImports,
    Duration? defaultIdempotencyTtl,
    zc.ZfaSingletonPolicy? singletonPolicy,
    zc.ZfaRecoveryPolicy? recoveryPolicy,
    bool? includeContainer,
    String? containerImport,
    String? processOwnerImport,
    Set<DurableStorageBackend>? durableBackends,
  }) => DiBootstrapSpec(
    className: className ?? this.className,
    jsonlStorageImport: jsonlStorageImport ?? this.jsonlStorageImport,
    sqliteStorageImport: sqliteStorageImport ?? this.sqliteStorageImport,
    durableBackends: durableBackends ?? this.durableBackends,
    durableUseCases: durableUseCases ?? this.durableUseCases,
    supervisedIntents: supervisedIntents ?? this.supervisedIntents,
    reactions: reactions ?? this.reactions,
    externalDependencies: externalDependencies ?? this.externalDependencies,
    extraImports: extraImports ?? this.extraImports,
    defaultIdempotencyTtl: defaultIdempotencyTtl ?? this.defaultIdempotencyTtl,
    singletonPolicy: singletonPolicy ?? this.singletonPolicy,
    recoveryPolicy: recoveryPolicy ?? this.recoveryPolicy,
    includeContainer: includeContainer ?? this.includeContainer,
    containerImport: containerImport ?? this.containerImport,
    processOwnerImport: processOwnerImport ?? this.processOwnerImport,
  );

  /// This spec with its policy defaults taken from a self-host contract.
  DiBootstrapSpec withContract(zc.ZfaDiBootstrapDescriptor contract) =>
      copyWith(
        singletonPolicy: contract.singletonPolicy,
        recoveryPolicy: contract.recoveryPolicy,
      );
}

/// AST-based generator emitting `ZuraffaBootstrap` (#106) via `code_builder`.
final class DiBootstrapFactory {
  /// Creates a factory that formats output with [formatter].
  const DiBootstrapFactory({this.formatter});

  final DartFormatter? formatter;

  /// Emits formatted Dart source for [spec].
  ///
  /// [coreVersion] is the kernel this emission targets. It decides whether the
  /// bootstrap declares the module lifecycle contract or inherits the kernel's:
  /// `zuraffa_core` 8.0.0-dev.34 ships `ZfaModule` (zuraffa_core#291), and a
  /// generated second declaration of the same name makes any consumer that
  /// imports both the generated bootstrap and `zuraffa_core/durable.dart` fail
  /// to compile.

  /// [value] as a single-quoted Dart string literal.
  static String _quote(String value) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\n', r'\n');
    return "'$escaped'";
  }
}

// ---------------------------------------------------------------------------
// Bootstrap AST emission.
//
// Folded in from lib/src/emitters/bootstrap_ast_emitter.dart: the pure
// code_builder AST emitter for the generated DI bootstrap. `DiBootstrapFactory`
// owns the artifact/binding plan; `BootstrapAstEmitter` turns a `BootstrapSpec`
// into the bootstrap source it emits.
// ---------------------------------------------------------------------------
