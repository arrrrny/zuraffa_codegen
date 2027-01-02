import 'dart:convert';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/context/context_store.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/dda/compiler/ast_scanner.dart';
import 'package:zuraffa_codegen/src/dda/compiler/build_pipeline.dart';
import 'package:zuraffa_codegen/src/dda/plugins/durable/durable_dda_plugin.dart';

import '../core/builder/factories/locked_zorphy_annotation.dart';
import '../support/zuraffa_core_gate.dart';

/// The minimal lockfile a session reads `lockedCoreVersion` from: the resolved
/// kernel version, so emitters gate the redundant zorphy import.
String get _coreLock =>
    'packages:\n'
    '  zuraffa_core:\n'
    '    dependency: "direct main"\n'
    '    version: "${resolvedCoreVersion()}"\n'
    'version: 1\n';

/// Compiles-clean gate for the declarative durable-task plugin (AGENTS.md
/// rule 4 / rule 15, issue #232).
///
/// The unit golden asserts what the emitter *says*; this gate writes the
/// plugin's REAL output into a temp package that depends on the resolved
/// `zuraffa_core`, resolves it, and runs the real analyzer with
/// `--fatal-infos`. It also pins the two kernel shapes the emitted code
/// depends on by name: `ZfaTaskPhase.typed<T>` and
/// `ZfaDurableUseCase.buildTask`.
void main() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) {
    markTestSkipped(
      'package_config.json not found (run `dart pub get`): the compiles-clean '
      'gate needs the resolved zuraffa_core dependency',
    );
    return;
  }
  final coreRoot = _zuraffaCorePackageRoot(config);
  if (coreRoot == null) {
    fail(
      'zuraffa_core is a direct dependency but its package root is not '
      'resolvable from package_config.json: the compiles-clean gate cannot run',
    );
  }

  /// The annotated source the plugin reads. It also declares every wire type
  /// the generated use case names, so the generated file's single import of
  /// this library is enough.
  const taskSource = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// A `@ZorphyValue`-shaped identity component: it has no JSON form of its
/// own, only its wire form.
final class SellerKey implements ZorphyWireEncodable {
  const SellerKey({required this.platform, required this.sellerId});

  final String platform;
  final String sellerId;

  @override
  Map<String, Object?> toWire() => <String, Object?>{
    'platform': platform,
    'sellerId': sellerId,
  };

  static SellerKey fromWire(Map<String, Object?> wire) => SellerKey(
    platform: wire['platform']! as String,
    sellerId: wire['sellerId']! as String,
  );
}

enum RefreshMode { full, incremental }

final class RefreshInput
    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const RefreshInput({
    required this.sellerId,
    required this.configVersion,
    required this.sellerKey,
    this.optionalSellerKey,
    required this.sellerKeys,
    required this.mode,
  });

  final String sellerId;
  final int configVersion;
  final SellerKey sellerKey;
  final SellerKey? optionalSellerKey;
  final List<SellerKey> sellerKeys;
  final RefreshMode mode;

  // `ZorphyPolymorphicBase.toWire` carries the recursion policy across a
  // generic hop (`{int depth = 0, int maxDepth = 64}`) as of
  // `zorphy_annotation` 3.7.0. A payload that does not bound its own recursion
  // may ignore them — the no-argument call still typechecks.
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{
        'sellerId': sellerId,
        'configVersion': configVersion,
        'sellerKey': sellerKey.toWire(),
        'optionalSellerKey': optionalSellerKey?.toWire(),
        'sellerKeys': <Object?>[
          for (final key in sellerKeys) key.toWire(),
        ],
        'mode': mode.name,
      };

  // `ZorphyIntentBase.intentDigest()` (3.7.0) is the canonical digest of the
  // intent's MEANING — its own name plus its payload — so a replay can verify
  // the intent through the base type instead of a `dynamic` call.
  @override
  String intentDigest() =>
      ZorphyIntentDigest.compute('RefreshInput', toWire());

  static ZorphyBoundaryResult<RefreshInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final sellerId = wire['sellerId'];
    final configVersion = wire['configVersion'];
    final sellerKey = wire['sellerKey'];
    final optionalSellerKey = wire['optionalSellerKey'];
    final sellerKeys = wire['sellerKeys'];
    final mode = wire['mode'];
    if (sellerId is! String ||
        configVersion is! int ||
        sellerKey is! Map<String, Object?> ||
        sellerKeys is! List<Object?> ||
        mode is! String) {
      return BoundaryErr<RefreshInput>(
        targetType: 'RefreshInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<RefreshInput>(
      RefreshInput(
        sellerId: sellerId,
        configVersion: configVersion,
        sellerKey: SellerKey.fromWire(sellerKey),
        optionalSellerKey: optionalSellerKey is Map<String, Object?>
            ? SellerKey.fromWire(optionalSellerKey)
            : null,
        sellerKeys: <SellerKey>[
          for (final key in sellerKeys)
            SellerKey.fromWire(key as Map<String, Object?>),
        ],
        mode: RefreshMode.values.byName(mode),
      ),
    );
  }
}

final class FetchOutput {
  const FetchOutput({required this.listingId});

  final String listingId;

  Map<String, Object?> toWire() => <String, Object?>{'listingId': listingId};

  static ZorphyBoundaryResult<FetchOutput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final listingId = wire['listingId'];
    if (listingId is! String) {
      return BoundaryErr<FetchOutput>(
        targetType: 'FetchOutput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<FetchOutput>(FetchOutput(listingId: listingId));
  }
}

final class PublishSummary {
  const PublishSummary({required this.published});

  final int published;

  Map<String, Object?> toWire() => <String, Object?>{'published': published};

  static ZorphyBoundaryResult<PublishSummary> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final published = wire['published'];
    if (published is! int) {
      return BoundaryErr<PublishSummary>(
        targetType: 'PublishSummary',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<PublishSummary>(PublishSummary(published: published));
  }
}

final class FanOutSummary {
  const FanOutSummary({required this.committed});

  final int committed;

  Map<String, Object?> toWire() => <String, Object?>{'committed': committed};

  static ZorphyBoundaryResult<FanOutSummary> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final committed = wire['committed'];
    if (committed is! int) {
      return BoundaryErr<FanOutSummary>(
        targetType: 'FanOutSummary',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<FanOutSummary>(FanOutSummary(committed: committed));
  }
}

final class ChildInput {
  const ChildInput({required this.key});

  final String key;

  Map<String, Object?> toWire() => <String, Object?>{'key': key};

  static ZorphyBoundaryResult<ChildInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final key = wire['key'];
    if (key is! String) {
      return BoundaryErr<ChildInput>(
        targetType: 'ChildInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<ChildInput>(ChildInput(key: key));
  }
}

final class ChildOutput {
  const ChildOutput({required this.done});

  final bool done;

  Map<String, Object?> toWire() => <String, Object?>{'done': done};

  static ZorphyBoundaryResult<ChildOutput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final done = wire['done'];
    if (done is! bool) {
      return BoundaryErr<ChildOutput>(
        targetType: 'ChildOutput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<ChildOutput>(ChildOutput(done: done));
  }
}

/// A public top-level in the declaration library: the generated library
/// imports this library unprefixed, so the re-emitted `backoff:` reference
/// resolves and the retry-policy emission is proven compilable, not just
/// string-matched.
Duration retryBackoff(int attempt) => Duration(seconds: attempt);

@ZfaDurableTask(
  name: 'RefreshListings',
  version: 1,
  identity: [
    #sellerId,
    #configVersion,
    #sellerKey,
    #optionalSellerKey,
    #sellerKeys,
    #mode,
  ],
  retryPolicy: ZfaTaskRetryPolicy(
    maxAttempts: 3,
    maxDelay: Duration(seconds: 5),
    backoff: retryBackoff,
  ),
)
class RefreshListings {
  const RefreshListings();

  @ZfaPhase(name: 'fetch', memoized: true)
  Future<Result<FetchOutput, AppFailure>> fetch(
    RefreshInput input,
    ZfaPhaseRuntime runtime,
  ) async {
    // The phase body owns the runtime, so a long phase renews its lease here.
    await runtime.renewLease();
    return Result<FetchOutput, AppFailure>.ok(
      FetchOutput(listingId: input.sellerId),
    );
  }

  @ZfaPhase(name: 'publish', compensate: #undoPublish)
  Future<Result<PublishSummary, AppFailure>> publish(
    FetchOutput input,
    ZfaPhaseRuntime runtime,
  ) async => Result<PublishSummary, AppFailure>.ok(
    PublishSummary(published: input.listingId.length),
  );

  Future<Result<void, AppFailure>> undoPublish(
    PublishSummary output,
    ZfaPhaseRuntime runtime,
  ) async => const Result<void, AppFailure>.ok(null);

  @ZfaPhase(name: 'verify')
  Future<Result<PublishSummary, AppFailure>> verify(
    PublishSummary input,
    ZfaPhaseRuntime runtime,
  ) async => Result<PublishSummary, AppFailure>.ok(input);

  @ZfaPhase(name: 'fanOut', children: [#childTasks])
  Future<Result<FanOutSummary, AppFailure>> fanOut(
    PublishSummary input,
    Map<String, ChildOutput> committed,
    ZfaPhaseRuntime runtime,
  ) async => Result<FanOutSummary, AppFailure>.ok(
    FanOutSummary(committed: committed.length + input.published),
  );

  Map<String, ZfaTask<ChildInput, ChildOutput>> childTasks(
    PublishSummary input,
  ) => const <String, ZfaTask<ChildInput, ChildOutput>>{};
}
''';

  /// Explicitly probes the kernel shapes the emitted code relies on, so a
  /// kernel re-export cannot hide a signature change (AGENTS.md rule 15).
  const probe = r'''
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'refresh_listings.dart';
import 'refresh_listings_usecase.dart';

ZfaTask<RefreshInput, FanOutSummary> probeBuildTask(
  RefreshListingsUseCase useCase,
  RefreshInput input,
) => useCase.buildTask(input);

ZfaTask<RefreshInput, FanOutSummary> probeBuildChildTask(
  RefreshListingsUseCase useCase,
  RefreshInput input,
) => useCase.buildChildTask(input, 'parent', 'child');

ZfaTaskPhase<int, int> probeTypedPhase() => ZfaTaskPhase.typed<int>(
  name: 'probe',
  decodeInput: (wire) => wire['value']! as int,
  encodeOutput: (value) => <String, Object?>{'value': value},
  execute: (input, runtime) async =>
      Result<int, AppFailure>.ok(input),
);
''';

  /// The runtime half of the gate: `ZfaTask.taskId` is the canonical JSON of
  /// `extractIdentity`, so it is where a raw `@ZorphyValue` / `Enum` identity
  /// entry throws. It runs in the fixture package, against the REAL emitted
  /// use case, not a re-typed copy of its identity map.
  const identityTest = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';

import 'package:zcg_dda_durable_fixture/refresh_listings.dart';
import 'package:zcg_dda_durable_fixture/refresh_listings_usecase.dart';

void main() {
  test('taskId canonicalizes @ZorphyValue, nullable @ZorphyValue? and Enum', () {
    final runner = ZfaTaskRunner(
      storage: InMemoryTaskStorage(),
      ownerId: 'identity-test',
    );
    final useCase = RefreshListingsUseCase(runner, const RefreshListings());
    final task = useCase.buildTask(
      const RefreshInput(
        sellerId: 'seller-1',
        configVersion: 1,
        sellerKey: SellerKey(platform: 'trendyol', sellerId: 'seller-1'),
        sellerKeys: <SellerKey>[
          SellerKey(platform: 'trendyol', sellerId: 'seller-1'),
          SellerKey(platform: 'hepsiburada', sellerId: 'seller-2'),
        ],
        mode: RefreshMode.full,
      ),
    );
    expect(
      task.taskId,
      'RefreshListings@v1#'
      '{"configVersion":1,"mode":"full","optionalSellerKey":null,'
      '"sellerId":"seller-1",'
      '"sellerKey":{"platform":"trendyol","sellerId":"seller-1"},'
      '"sellerKeys":[{"platform":"trendyol","sellerId":"seller-1"},'
      '{"platform":"hepsiburada","sellerId":"seller-2"}]}',
    );
  });
}
''';

  /// Writes the support library, the plugin's emitted use case and the probe
  /// into a fresh package that depends on the resolved `zuraffa_core`,
  /// resolves it, and runs the real analyzer.
  Future<Directory> analyzeEmitted() async {
    final node = const AstScanner()
        .scan(taskSource, origin: 'lib/refresh_listings.dart')
        .single;
    final plugin = DurableDdaPlugin(coreVersion: zuraffaCoreVersion());
    final header = plugin.generatedHeader;
    final useCase = CodeBuilderFactory.emit(
      Library((library) {
        if (header != null) library.comments.add(header);
        library.body.addAll(plugin.emitAll(node));
      }),
    );
    // The analyzer below can only prove what the fixture actually emits: a
    // dropped retry policy would analyze clean while testing nothing.
    expect(
      useCase,
      contains('retryPolicy: ZfaTaskRetryPolicy('),
      reason: 'the fixture must exercise the retry-policy emission',
    );
    // The fixture's `fetch` REQUIRES the runtime (it renews its lease in the
    // body), so the analyze below fails if the emitter ever stops passing it.
    expect(
      useCase,
      contains('refreshListings.fetch('),
      reason: 'the phase body receives the runtime it renews its lease through',
    );

    final temp = await Directory.systemTemp.createTemp('zcg_dda_durable_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_durable_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      // Pinned to the annotation this checkout locks, the surface the fixture
      // source below is written against: `toWire({int depth, int maxDepth})`
      // and `ZorphyIntentBase.intentDigest()`. A caret (`^3.3.4`, then
      // `^3.7.0`) is what let a new annotation release drift this gate red
      // without a single line of this repo changing.
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
    for (final entry in <String, String>{
      'lib/refresh_listings.dart': taskSource,
      'lib/refresh_listings_usecase.dart': useCase,
      'lib/probe.dart': probe,
      'test/identity_test.dart': identityTest,
    }.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted output does not analyze clean:\n'
          '${analyze.stdout}\n'
          '--- emitted use case ---\n$useCase',
    );
    return temp;
  }

  /// Emits the plugin's use case for [source] (scanned at [origin]) without
  /// writing a package — the fast, in-process half of the regression.
  String emitDurableSource(String source, {required String origin}) {
    final node = const AstScanner().scan(source, origin: origin).single;
    final plugin = DurableDdaPlugin(coreVersion: zuraffaCoreVersion());
    final header = plugin.generatedHeader;
    return CodeBuilderFactory.emit(
      Library((library) {
        if (header != null) library.comments.add(header);
        library.body.addAll(plugin.emitAll(node));
      }),
    );
  }

  /// Writes [supportSource] and the plugin's [useCase] into a temp package
  /// that depends on the resolved `zuraffa_core`, resolves it, and runs the
  /// real analyzer with `--fatal-infos` — the compiles-clean gate (AGENTS.md
  /// rule 4) for a fixture the caller assembled.
  Future<void> analyzeGeneratedPair({
    required String supportSource,
    required String useCase,
    required String supportName,
    required String generatedName,
  }) async {
    final temp = await Directory.systemTemp.createTemp('zcg_dda_originput_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_durable_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
    for (final entry in <String, String>{
      supportName: supportSource,
      generatedName: useCase,
    }.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted output does not analyze clean:\n'
          '${analyze.stdout}\n'
          '--- emitted use case ---\n$useCase',
    );
  }

  test(
    'the declarative durable use case analyzes clean against the kernel',
    () async {
      await analyzeEmitted();
    },
  );

  /// The issue #1861 shape: a non-first phase that declares the ORIGINAL task
  /// input as an extra leading parameter between the chain input and the
  /// runtime. The generated execute closure must thread the task input to it.
  const originalInputTaskSource = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class BatchInput
    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const BatchInput(this.id);
  final String id;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};

  @override
  String intentDigest() => ZorphyIntentDigest.compute('BatchInput', toWire());

  static ZorphyBoundaryResult<BatchInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<BatchInput>(
        targetType: 'BatchInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<BatchInput>(BatchInput(id));
  }
}

final class Mid {
  const Mid(this.id);
  final String id;

  Map<String, Object?> toWire() => <String, Object?>{'id': id};

  static ZorphyBoundaryResult<Mid> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<Mid>(
        targetType: 'Mid',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Mid>(Mid(id));
  }
}

final class Out {
  const Out(this.loaded, this.original);
  final String loaded;
  final String original;

  Map<String, Object?> toWire() => <String, Object?>{
    'loaded': loaded,
    'original': original,
  };

  static ZorphyBoundaryResult<Out> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final loaded = wire['loaded'];
    final original = wire['original'];
    if (loaded is! String || original is! String) {
      return BoundaryErr<Out>(
        targetType: 'Out',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<Out>(Out(loaded, original));
  }
}

@ZfaDurableTask(
  name: 'BatchJob',
  version: 1,
  identity: [#id],
)
class BatchJob {
  const BatchJob();

  @ZfaPhase(name: 'load')
  Future<Result<Mid, AppFailure>> load(
    BatchInput input,
    ZfaPhaseRuntime runtime,
  ) async => Result<Mid, AppFailure>.ok(Mid(input.id));

  // A NON-first phase: the first parameter is the chain input (Mid, the
  // committed output of `load`), the second is the ORIGINAL task input
  // (BatchInput), the last is the runtime.
  @ZfaPhase(name: 'reload')
  Future<Result<Out, AppFailure>> reload(
    Mid input,
    BatchInput original,
    ZfaPhaseRuntime runtime,
  ) async => Result<Out, AppFailure>.ok(Out(input.id, original.id));
}
''';

  test(
    'a non-first phase receives the original task input (issue #1861)',
    () async {
      const origin = 'lib/batch_job.dart';
      final useCase = emitDurableSource(
        originalInputTaskSource,
        origin: origin,
      );
      // Fast proof: the generated execute closure threads the original task
      // input alongside the chain input into the non-first phase.
      expect(
        useCase,
        contains('_batchJob.reload(stepInput, input, runtime)'),
        reason: 'the non-first phase must receive the original task input',
      );
      // Real gate: the emitted package analyzes clean against the kernel.
      await analyzeGeneratedPair(
        supportSource: originalInputTaskSource,
        useCase: useCase,
        supportName: origin,
        generatedName: 'lib/batch_job_usecase.dart',
      );
    },
  );

  /// The cross-file / cross-package fixture (zuraffa_codegen#1362): the phase
  /// wire types live in a relative sibling file and a foreign package, and the
  /// commit phase is fenced with pending compensation and idempotency.
  ///
  /// The kernel's `ZfaPhase` does not yet declare the fencing arguments, so
  /// the fixture declares the annotation locally, exactly as the sibling DDA
  /// gate declares `ZfaRoute`: the emitted use case only names the kernel's
  /// `ZfaTaskPhase`, and the analyzer proves the emitted imports and guard.
  const crossFileTask = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:wire_contract/wire_contract.dart';

import 'phase/fetch_phase.dart';

class ZfaPhase {
  const ZfaPhase({
    required this.name,
    this.compensatePending,
    this.idempotent = false,
    this.replaySafe = false,
  });

  final String name;
  final Symbol? compensatePending;
  final bool idempotent;
  final bool replaySafe;
}

final class CommitReceipt {
  const CommitReceipt({required this.receiptId});

  final String receiptId;

  Map<String, Object?> toWire() => <String, Object?>{'receiptId': receiptId};

  static ZorphyBoundaryResult<CommitReceipt> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<CommitReceipt>(
    CommitReceipt(receiptId: wire['receiptId']! as String),
  );
}

@ZfaDurableTask(name: 'ScrapePage', version: 2, identity: [#url])
class ScrapePage {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchPhaseOutput, AppFailure>> fetch(
    ScrapeTarget input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(
    name: 'commit',
    compensatePending: #undoPending,
    idempotent: true,
    replaySafe: true,
  )
  Future<Result<CommitReceipt, AppFailure>> commit(
    FetchPhaseOutput input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Future<Result<void, AppFailure>> undoPending(
    FetchPhaseOutput pending,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

  test('cross-file and cross-package phase types analyze clean', () async {
    final temp = await Directory.systemTemp.createTemp('zcg_dda_cross_file_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final files = <String, String>{
      'pubspec.yaml':
          'name: zcg_dda_cross_file_fixture\n'
          'publish_to: none\n'
          'environment:\n  sdk: ^3.9.0\n'
          'dependencies:\n'
          '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
          '  zuraffa_core:\n'
          '    path: ${coreRoot.path}\n'
          '  wire_contract:\n'
          '    path: wire_contract\n',
      'wire_contract/pubspec.yaml':
          'name: wire_contract\n'
          'publish_to: none\n'
          'environment:\n  sdk: ^3.9.0\n'
          'dependencies:\n'
          '  zorphy_annotation: ${lockedZorphyAnnotation()}\n',
      'wire_contract/lib/wire_contract.dart': "export 'src/target.dart';",
      'wire_contract/lib/src/target.dart': '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

final class ScrapeTarget
    implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const ScrapeTarget({required this.url});

  final String url;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'url': url};

  static ZorphyBoundaryResult<ScrapeTarget> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<ScrapeTarget>(
    ScrapeTarget(url: wire['url']! as String),
  );
}
''',
      'lib/phase/fetch_phase.dart': '''
import 'package:zorphy_annotation/zorphy_annotation.dart';

final class FetchPhaseOutput {
  const FetchPhaseOutput({required this.body});

  final String body;

  Map<String, Object?> toWire() => <String, Object?>{'body': body};

  static ZorphyBoundaryResult<FetchPhaseOutput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<FetchPhaseOutput>(
    FetchPhaseOutput(body: wire['body']! as String),
  );
}
''',
      'lib/scrape_page_task.dart': crossFileTask,
    };
    for (final entry in files.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    // Scan through the session filesystem, exactly as the pipeline does: the
    // resolved package_config is what makes the package import resolvable.
    final fs = DefaultFileSystem(root: temp.path);
    final node = (await const AstScanner().scanFile(
      fs,
      'lib/scrape_page_task.dart',
    )).single;
    final plugin = DurableDdaPlugin(
      fileSystem: fs,
      coreVersion: zuraffaCoreVersion(),
    );
    final header = plugin.generatedHeader;
    final useCase = CodeBuilderFactory.emit(
      Library((library) {
        if (header != null) library.comments.add(header);
        library.body.addAll(plugin.emitAll(node));
      }),
    );
    // The gate can only prove what the fixture emits: assert the two exact
    // cross-file imports and the guard before analyzing them for real.
    expect(useCase, contains("import 'phase/fetch_phase.dart';"));
    expect(
      useCase,
      contains("import 'package:wire_contract/wire_contract.dart';"),
    );
    expect(useCase, contains('compensatePending: (pendingInput, runtime) =>'));
    expect(useCase, contains('executeOnce<CommitReceipt>('));
    expect(useCase, contains('replayPolicy: ZfaReplayPolicy.safe'));

    File(p.join(temp.path, 'lib', 'scrape_page_usecase.dart'))
        .writeAsStringSync(useCase);

    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted cross-file output does not analyze clean:\n'
          '${analyze.stdout}\n'
          '${analyze.stderr}\n'
          '--- emitted use case ---\n$useCase',
    );
  });
  test('the declarative durable taskId canonicalizes ZorphyValue and Enum '
      'identity fields', () async {
    final temp = await analyzeEmitted();
    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'test',
      '-j',
      '2',
      'test/identity_test.dart',
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted extractIdentity is not wire-canonical:\n'
          '${run.stdout}\n${run.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  /// Issue #1760 bug: the DDA emitter calls a private `@ZfaPhase` method from
  /// the generated library, which is a separate library, so the emitted
  /// `.zfa.dart` fails to compile on cross-library private access. This is
  /// the reproduction; it goes green when the emitter emits private-safe
  /// output (a same-library part or a safe shim).
  const privatePhaseTask = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class FetchIn implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const FetchIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
  String intentDigest() => ZorphyIntentDigest.compute('FetchIn', toWire());
  static ZorphyBoundaryResult<FetchIn> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<FetchIn>(FetchIn(id: wire['id']! as String));
}

final class FetchOut {
  const FetchOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<FetchOut> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<FetchOut>(FetchOut(value: wire['value']! as String));
}

@ZfaDurableTask(name: 'PrivateTask', version: 1, identity: [#id])
class PrivateTask {
  @ZfaPhase(name: 'fetch')
  Future<Result<FetchOut, AppFailure>> _fetch(
    FetchIn input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  @ZfaPhase(name: 'parse')
  Future<Result<FetchOut, AppFailure>> _parse(
    FetchOut input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

  test(
    'a private @ZfaPhase method emits a .zfa.dart that analyzes clean',
    () async {
      // Drive the real pipeline: the scanner routes the task, the emitter emits
      // the use case calling same-library wrappers, and the companion operation
      // appends those wrappers to the annotated library — all in one commit.
      final fs = InMemoryFileSystem()
        ..seed('pubspec.lock', _coreLock)
        ..seed('lib/private_task.dart', privatePhaseTask);
      final result = await BuildPipeline().run(
        GenerationContext(
          fileSystem: fs,
          store: ContextStore(),
          options: const GenerationOptions(outputDir: 'lib'),
        ),
      );
      expect(result.success, isTrue, reason: 'pipeline commit failed');
      final annotated = fs.files['lib/private_task.dart']!;
      final useCase = fs.files['lib/private_task_usecase.dart']!;
      // The generated file calls the wrapper, not the private method directly.
      expect(useCase, contains('zfaPrivateTask_fetch('));
      expect(useCase, contains('zfaPrivateTask_parse('));
      expect(useCase, isNot(contains('_privateTask._fetch')));
      // The companion appended the delegating wrapper to the annotated library.
      expect(annotated, contains('zfaPrivateTask_fetch('));
      expect(annotated, contains('zfaPrivateTask_parse('));
      expect(annotated, contains('instance._fetch('));
      expect(annotated, contains('instance._parse('));

      final temp = await Directory.systemTemp.createTemp('zcg_dda_private_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zcg_dda_private_fixture\n'
        'publish_to: none\n'
        'environment:\n  sdk: ^3.9.0\n'
        'dependencies:\n'
        '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        'dev_dependencies:\n'
        '  test: ^1.34.0\n',
      );
      for (final entry in <String, String>{
        'lib/private_task.dart': annotated,
        'lib/private_task_usecase.dart': useCase,
      }.entries) {
        final file = File(p.join(temp.path, entry.key));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      final analyze = await Process.run(Platform.resolvedExecutable, <String>[
        'analyze',
        '--fatal-infos',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted output does not analyze clean:\n'
            '${analyze.stdout}\n'
            '--- emitted use case ---\n$useCase',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  /// Issue #1760 acceptance 1: the DDA emitter exposes a phase-wrap extension
  /// so a consumer injects cross-cutting phase behavior (here a generic tracker)
  /// into every generated phase execute closure, without a hand-built ZfaTask
  /// literal. Driven through the real pipeline and compiled clean.
  const wrappedPhaseTask = r'''
import 'dart:async';

import 'package:zorphy_annotation/zorphy_annotation.dart';
// The kernel's ZfaDurableTask does not yet declare a `phaseWrapper` parameter
// (an upstream zuraffa_core annotation addition); the fixture declares it
// locally with the argument, exactly as the cross-file gate declares its local
// ZfaPhase, so the fixture compiles and the emitter reads the argument.
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart' hide ZfaDurableTask;

class ZfaDurableTask {
  const ZfaDurableTask({
    required this.name,
    required this.version,
    required this.identity,
    this.phaseWrapper,
  });
  final String name;
  final int version;
  final List<Symbol> identity;
  final String? phaseWrapper;
}

/// The consumer's cross-cutting phase tracker, generic so the emitter can
/// instantiate it per phase. Returns a `Future` (not `FutureOr`) so the
/// generated non-async execute closure matches the kernel's execute context.
/// A real tracker would observe the phase; here it calls through, proving the
/// seam compiles and the closure is preserved.
Future<Result<O, AppFailure>> trackPhase<I, O>(
  Future<Result<O, AppFailure>> Function(I, ZfaPhaseRuntime) execute,
  I stepInput,
  ZfaPhaseRuntime runtime,
) async => execute(stepInput, runtime);

final class WrapIn implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const WrapIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) => {'id': id};
  @override
  String intentDigest() => ZorphyIntentDigest.compute('WrapIn', toWire());
  static ZorphyBoundaryResult<WrapIn> fromWire(Map<String, Object?> wire, {required ZorphyWireMode mode}) =>
      BoundaryOk<WrapIn>(WrapIn(id: wire['id']! as String));
}

final class WrapOut {
  const WrapOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => {'value': value};
  static ZorphyBoundaryResult<WrapOut> fromWire(Map<String, Object?> wire, {required ZorphyWireMode mode}) =>
      BoundaryOk<WrapOut>(WrapOut(value: wire['value']! as String));
}

@ZfaDurableTask(name: 'WrappedTask', version: 1, identity: [#id], phaseWrapper: 'trackPhase')
class WrappedTask {
  @ZfaPhase(name: 'one')
  Future<Result<WrapOut, AppFailure>> one(WrapIn input, ZfaPhaseRuntime runtime) async => throw UnimplementedError();

  @ZfaPhase(name: 'two')
  Future<Result<WrapOut, AppFailure>> two(WrapOut input, ZfaPhaseRuntime runtime) async => throw UnimplementedError();
}
''';

  test('a phaseWrapper wraps every phase execute and analyzes clean', () async {
    final fs = InMemoryFileSystem()
      ..seed('pubspec.lock', _coreLock)
      ..seed('lib/wrapped_task.dart', wrappedPhaseTask);
    final result = await BuildPipeline().run(
      GenerationContext(
        fileSystem: fs,
        store: ContextStore(),
        options: const GenerationOptions(outputDir: 'lib'),
      ),
    );
    expect(result.success, isTrue, reason: 'pipeline commit failed');
    final annotated = fs.files['lib/wrapped_task.dart']!;
    final useCase = fs.files['lib/wrapped_task_usecase.dart']!;
    // Every phase execute is wrapped in a per-phase instantiation of the
    // consumer's generic tracker.
    expect(useCase, contains('trackPhase<'));
    expect(useCase, contains('trackPhase<WrapIn, WrapOut>'));
    expect(useCase, contains('trackPhase<WrapOut, WrapOut>'));
    // The tracker itself is the consumer's, already in the annotated library.
    expect(
      annotated,
      contains('Future<Result<O, AppFailure>> trackPhase<I, O>('),
    );

    final temp = await Directory.systemTemp.createTemp('zcg_dda_wrap_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_wrap_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
    for (final entry in <String, String>{
      'lib/wrapped_task.dart': annotated,
      'lib/wrapped_task_usecase.dart': useCase,
    }.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted output does not analyze clean:\n'
          '${analyze.stdout}\n'
          '--- emitted use case ---\n$useCase',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  /// Review finding on #1763 (durable_dda_plugin.dart:470): a phase with a
  /// private execute AND a private compensate used to emit only the execute
  /// wrapper — the ternary picked one method per phase — so the generated use
  /// case called an undefined `zfa..._undo` in the emitted package. This
  /// fixture pins that combination (the fix also collects the
  /// compensatePending wrapper); it fails (undefined_method on the compensate
  /// wrapper) before the fix.
  const privateCompensateTask = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class CompIn implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const CompIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
  String intentDigest() => ZorphyIntentDigest.compute('CompIn', toWire());
  static ZorphyBoundaryResult<CompIn> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<CompIn>(CompIn(id: wire['id']! as String));
}

final class CompOut {
  const CompOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<CompOut> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<CompOut>(CompOut(value: wire['value']! as String));
}

@ZfaDurableTask(name: 'CompTask', version: 1, identity: [#id])
class CompTask {
  @ZfaPhase(name: 'd', compensate: #_undo)
  Future<Result<CompOut, AppFailure>> _two(
    CompIn input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Future<Result<CompOut, AppFailure>> _undo(
    CompOut input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

  test(
    'a phase with private execute and private compensate appends every wrapper',
    () async {
      final fs = InMemoryFileSystem()
        ..seed('pubspec.lock', _coreLock)
        ..seed('lib/comp_task.dart', privateCompensateTask);
      final result = await BuildPipeline().run(
        GenerationContext(
          fileSystem: fs,
          store: ContextStore(),
          options: const GenerationOptions(outputDir: 'lib'),
        ),
      );
      expect(result.success, isTrue, reason: 'pipeline commit failed');
      final annotated = fs.files['lib/comp_task.dart']!;
      final useCase = fs.files['lib/comp_task_usecase.dart']!;
      // The use case calls all three wrappers...
      expect(useCase, contains('zfaCompTask_two('));
      expect(useCase, contains('zfaCompTask_undo('));
      // ...and the companion appended the delegating wrapper — before the fix
      // only the execute wrapper was appended.
      expect(annotated, contains('zfaCompTask_two('));
      expect(annotated, contains('zfaCompTask_undo('));
      expect(annotated, contains('instance._undo('));

      final temp = await Directory.systemTemp.createTemp('zcg_dda_comp_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zcg_dda_comp_fixture\n'
        'publish_to: none\n'
        'environment:\n  sdk: ^3.9.0\n'
        'dependencies:\n'
        '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        'dev_dependencies:\n'
        '  test: ^1.34.0\n',
      );
      for (final entry in <String, String>{
        'lib/comp_task.dart': annotated,
        'lib/comp_task_usecase.dart': useCase,
      }.entries) {
        final file = File(p.join(temp.path, entry.key));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      final analyze = await Process.run(Platform.resolvedExecutable, <String>[
        'analyze',
        '--fatal-infos',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted output does not analyze clean:\n'
            '${analyze.stdout}\n'
            '--- emitted annotated library ---\n$annotated',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  /// Review finding on #2255 (durable_dda_plugin.dart:409-419): a private
  /// compensate with required+optional named params and defaulted optionals
  /// made the emitter append TWO brace groups (syntax error) and drop every
  /// default (`missing_default_value_for_parameter` for a non-nullable
  /// optional, silently lost for a nullable one). The compiled artifact here
  /// is the ANNOTATED library — original task source plus the appended
  /// wrapper — compiled with `dart analyze --fatal-infos`. (The full
  /// `BuildPipeline` does not generate a private compensate with named params
  /// at all — a separate pre-existing limitation, verified on the untouched
  /// base — and the generated call site omits the private method's named
  /// params, another pre-existing issue the reviewer excluded. Neither is
  /// this finding; the appended wrapper is.) It fails before the fix and
  /// analyzes clean after.
  const defaultedNamedCompensateTask = r'''
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

@ZfaDurableTask(name: 'DefaultedTask', version: 1, identity: [#id])
class DefaultedTask {
  @ZfaPhase(name: 'd', compensate: #_undoDefaulted)
  Future<Result<String, AppFailure>> run(
    String input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();

  Future<void> _undoDefaulted(
    String committed,
    ZfaPhaseRuntime runtime,
    {required String reason, String mode = 'safe', int? retries = 3}
  ) async => throw UnimplementedError();
}
''';

  test('a private compensate with required+optional named params and defaulted '
      'optionals emits a compiling wrapper (review #2255)', () async {
    // The appended wrapper is what this finding is about, so compile the
    // annotated library the companion operation produces — original task
    // source plus the appended wrapper — against the real kernel. The
    // generated use case is not exercised here (its call site omits the
    // private method's named params: pre-existing, see the doc above).
    final fs = InMemoryFileSystem()
      ..seed('lib/defaulted_task.dart', defaultedNamedCompensateTask);
    final node = const AstScanner()
        .scan(defaultedNamedCompensateTask, origin: 'lib/defaulted_task.dart')
        .single;
    final ops = DurableDdaPlugin(fileSystem: fs).companionOperations(node);
    expect(ops, hasLength(1));
    final content = ops.single.content;
    expect(content, isNotNull);
    final composed = defaultedNamedCompensateTask + content!;
    // ONE named group with the defaults rendered, required first — not two
    // brace groups and not a dropped default.
    expect(
      composed,
      contains(
        "{required String reason, String mode = 'safe', int? retries = 3}",
      ),
    );
    expect(composed, isNot(contains('}, {')));

    final temp = await Directory.systemTemp.createTemp('zcg_dda_def_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_def_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
    Directory(p.join(temp.path, 'lib')).createSync(recursive: true);
    File(p.join(temp.path, 'lib/defaulted_task.dart'))
        .writeAsStringSync(composed);
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted wrapper does not analyze clean:\n'
          '${analyze.stdout}\n'
          '${analyze.stderr}\n'
          '--- annotated library (original + appended wrapper) ---\n$composed',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  /// Review finding on #1763 (decorator_dispatcher.dart:155): two tasks in one
  /// annotated file each needing a same-library companion emitted one append
  /// op per declaration on the same path, and the transaction rejected the
  /// batch (`duplicate operation in one batch`) — the whole generation failed.
  /// The dispatcher now merges companion appends per path into a single append;
  /// this fixture fails the commit before that fix.
  const twoPrivateTasksOneFile = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class AlphaIn implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const AlphaIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
  String intentDigest() => ZorphyIntentDigest.compute('AlphaIn', toWire());
  static ZorphyBoundaryResult<AlphaIn> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<AlphaIn>(AlphaIn(id: wire['id']! as String));
}

final class AlphaOut {
  const AlphaOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<AlphaOut> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<AlphaOut>(AlphaOut(value: wire['value']! as String));
}

final class BetaIn implements ZorphyIntentBase, ZorphyBoundedWireEncodable {
  const BetaIn({required this.id});
  final String id;
  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
  String intentDigest() => ZorphyIntentDigest.compute('BetaIn', toWire());
  static ZorphyBoundaryResult<BetaIn> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<BetaIn>(BetaIn(id: wire['id']! as String));
}

final class BetaOut {
  const BetaOut({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<BetaOut> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<BetaOut>(BetaOut(value: wire['value']! as String));
}

@ZfaDurableTask(name: 'TaskA', version: 1, identity: [#id])
class TaskA {
  @ZfaPhase(name: 'run')
  Future<Result<AlphaOut, AppFailure>> _runA(
    AlphaIn input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}

@ZfaDurableTask(name: 'TaskB', version: 1, identity: [#id])
class TaskB {
  @ZfaPhase(name: 'run')
  Future<Result<BetaOut, AppFailure>> _runB(
    BetaIn input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
''';

  test(
    'two private-phase tasks in one annotated file commit and analyze clean',
    () async {
      final fs = InMemoryFileSystem()
        ..seed('pubspec.lock', _coreLock)
        ..seed('lib/multi_task.dart', twoPrivateTasksOneFile);
      final result = await BuildPipeline().run(
        GenerationContext(
          fileSystem: fs,
          store: ContextStore(),
          options: const GenerationOptions(outputDir: 'lib'),
        ),
      );
      expect(
        result.success,
        isTrue,
        reason: 'pipeline commit failed: ${result.commit.conflicts}',
      );
      final annotated = fs.files['lib/multi_task.dart']!;
      // One merged companion append carries BOTH tasks' wrappers.
      expect(annotated, contains('zfaTaskA_runA('));
      expect(annotated, contains('zfaTaskB_runB('));
      expect(annotated, contains('instance._runA('));
      expect(annotated, contains('instance._runB('));
      // Both generated use cases call their wrapper.
      final useCases = fs.files.entries
          .where((e) => e.key.endsWith('_usecase.dart'))
          .map((e) => e.value)
          .join();
      expect(useCases, contains('zfaTaskA_runA('));
      expect(useCases, contains('zfaTaskB_runB('));

      final temp = await Directory.systemTemp.createTemp('zcg_dda_multi_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zcg_dda_multi_fixture\n'
        'publish_to: none\n'
        'environment:\n  sdk: ^3.9.0\n'
        'dependencies:\n'
        '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        'dev_dependencies:\n'
        '  test: ^1.34.0\n',
      );
      for (final entry in fs.files.entries) {
        if (entry.key == 'pubspec.lock') continue;
        final file = File(p.join(temp.path, entry.key));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      final analyze = await Process.run(Platform.resolvedExecutable, <String>[
        'analyze',
        '--fatal-infos',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted output does not analyze clean:\n'
            '${analyze.stdout}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  /// Issue #1844 acceptance, end to end: custom strict/normalizing wire
  /// codecs, a declaration-method codec resolving a dynamic `Object?` output
  /// at runtime, and child-task lineage on tasks with NO fan-out phase. The
  /// fixtures declare local `ZfaDurableTask`/`ZfaPhase` stubs carrying the
  /// new codec arguments (the resolved zuraffa_core predates the annotation
  /// fields, exactly like the `phaseWrapper` fixture above), drive the real
  /// plugin through `BuildPipeline`, and run `dart analyze --fatal-infos` plus
  /// a runtime probe over the emitted use cases.
  const customCodecFixture = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart' hide ZfaDurableTask, ZfaPhase;

// The kernel annotations do not yet declare the codec arguments (an upstream
// zuraffa_core addition); the fixture declares them locally with the same
// parameter names so the emitter reads them from source.
class ZfaDurableTask {
  const ZfaDurableTask({
    required this.name,
    required this.version,
    this.identity = const <Symbol>[],
    this.retryPolicy,
    this.phaseWrapper,
    this.decodeInitialInput,
    this.encodeInitialInput,
    this.decodeFinalOutput,
  });
  final String name;
  final int version;
  final List<Symbol> identity;
  final Object? retryPolicy;
  final String? phaseWrapper;
  final Object? decodeInitialInput;
  final Object? encodeInitialInput;
  final Object? decodeFinalOutput;
}

class ZfaPhase {
  const ZfaPhase({
    required this.name,
    this.memoized = false,
    this.compensate,
    this.children = const <Symbol>[],
    this.concurrency = 1,
    this.partialFailures = false,
    this.decodeInput,
    this.encodeInput,
    this.decodeOutput,
    this.encodeOutput,
  });
  final String name;
  final bool memoized;
  final Symbol? compensate;
  final List<Symbol> children;
  final int concurrency;
  final bool partialFailures;
  final Object? decodeInput;
  final Object? encodeInput;
  final Object? decodeOutput;
  final Object? encodeOutput;
}

final class CodecIntent
    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const CodecIntent({required this.id});
  final String id;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};

  @override
  String intentDigest() => ZorphyIntentDigest.compute('CodecIntent', toWire());

  static ZorphyBoundaryResult<CodecIntent> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<CodecIntent>(
        targetType: 'CodecIntent',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<CodecIntent>(CodecIntent(id: id));
  }
}

final class StrictPlan {
  const StrictPlan({required this.mode});
  final String mode;
  Map<String, Object?> toWire() => <String, Object?>{'mode': mode};
  static ZorphyBoundaryResult<StrictPlan> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final raw = wire['mode'];
    if (raw is! String) {
      return BoundaryErr<StrictPlan>(
        targetType: 'StrictPlan',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<StrictPlan>(StrictPlan(mode: raw));
  }
}

final class StrictReceipt {
  const StrictReceipt({required this.value});
  final String value;
  Map<String, Object?> toWire() => <String, Object?>{'value': value};
  static ZorphyBoundaryResult<StrictReceipt> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final raw = wire['value'];
    if (raw is! String) {
      return BoundaryErr<StrictReceipt>(
        targetType: 'StrictReceipt',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<StrictReceipt>(StrictReceipt(value: raw));
  }
}

/// Hand-tuned strict/normalizing decoders, top-level like the engine's: a
/// rejected checkpoint is a typed [AppFailure], never a raw `StateError`.
StrictPlan decodeStrictPlan(Map<String, Object?> wire) =>
    StrictPlan.fromWire(<String, Object?>{
      ...wire,
      'mode': 'strict:${wire['mode']}',
    }, mode: ZorphyWireMode.strict).fold(
      (value) => value,
      (error) => throw AppFailure.boundaryViolation(
        message: 'the plan checkpoint does not decode',
        violations: error.violations,
        code: 'checkpoint.plan',
      ),
    );

StrictReceipt decodeStrictReceipt(Map<String, Object?> wire) =>
    StrictReceipt.fromWire(wire, mode: ZorphyWireMode.strict).fold(
      (value) => value,
      (error) => throw AppFailure.boundaryViolation(
        message: 'the receipt checkpoint does not decode',
        violations: error.violations,
        code: 'checkpoint.receipt',
      ),
    );

CodecIntent decodeCodecIntent(Map<String, Object?> wire) =>
    CodecIntent.fromWire(wire, mode: ZorphyWireMode.strict).fold(
      (value) => value,
      (error) => throw AppFailure.boundaryViolation(
        message: 'the intent checkpoint does not decode',
        violations: error.violations,
        code: 'intent.codec',
      ),
    );

Map<String, Object?> encodeCodecIntent(CodecIntent value) => value.toWire();

@ZfaDurableTask(
  name: 'CodecTask',
  version: 1,
  identity: <Symbol>[#id],
  decodeInitialInput: 'decodeCodecIntent',
  encodeInitialInput: 'encodeCodecIntent',
  decodeFinalOutput: 'decodeStrictReceipt',
)
final class CodecTask {
  const CodecTask();

  @ZfaPhase(
    name: 'plan',
    decodeInput: 'decodeCodecIntent',
    encodeInput: 'encodeCodecIntent',
    decodeOutput: 'decodeStrictPlan',
  )
  Future<Result<StrictPlan, AppFailure>> plan(
    CodecIntent input,
    ZfaPhaseRuntime runtime,
  ) async => Result<StrictPlan, AppFailure>.ok(
    const StrictPlan(mode: 'planned'),
  );

  @ZfaPhase(
    name: 'finish',
    decodeInput: 'decodeStrictPlan',
    decodeOutput: 'decodeStrictReceipt',
  )
  Future<Result<StrictReceipt, AppFailure>> finish(
    StrictPlan input,
    ZfaPhaseRuntime runtime,
  ) async => Result<StrictReceipt, AppFailure>.ok(
    StrictReceipt(value: input.mode),
  );
}

/// A codec resolved at runtime from a declaration field (the registry the
/// issue names, e.g. `ProjectorRegistry.of(...).decodeReceipt`).
final class ReceiptCodecRegistry {
  const ReceiptCodecRegistry();

  Object? decode(String id, Map<String, Object?> wire) => <String, Object?>{
    'projector': id,
    'wire': wire['value'],
  };

  Map<String, Object?> encode(Object? value) => <String, Object?>{
    'value': value,
  };
}

@ZfaDurableTask(
  name: 'DynamicTask',
  version: 1,
  identity: <Symbol>[#id],
  decodeInitialInput: 'decodeCodecIntent',
  encodeInitialInput: 'encodeCodecIntent',
  decodeFinalOutput: #decodeFinalOutput,
)
final class DynamicTask {
  const DynamicTask(this.registry);
  final ReceiptCodecRegistry registry;

  @ZfaPhase(
    name: 'project',
    decodeInput: 'decodeCodecIntent',
    encodeInput: 'encodeCodecIntent',
    decodeOutput: #decodeProjected,
    encodeOutput: #encodeProjected,
  )
  Future<Result<Object?, AppFailure>> project(
    CodecIntent input,
    ZfaPhaseRuntime runtime,
  ) async => Result<Object?, AppFailure>.ok(<String, Object?>{
    'value': input.id,
  });

  Object? decodeFinalOutput(CodecIntent input, Map<String, Object?> wire) =>
      registry.decode(input.id, wire);

  Object? decodeProjected(CodecIntent input, Map<String, Object?> wire) =>
      registry.decode(input.id, wire);

  Map<String, Object?> encodeProjected(CodecIntent input, Object? value) =>
      registry.encode(value);
}
''';

  const customCodecProbe = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart' show AppFailure;
import 'package:zcg_dda_codec_fixture/codec_task.dart';
import 'package:zcg_dda_codec_fixture/codec_task_usecase.dart';
import 'package:zcg_dda_codec_fixture/dynamic_task_usecase.dart';

ZfaTaskRunner runner() =>
    ZfaTaskRunner(storage: InMemoryTaskStorage(), ownerId: 'codec-probe');

void main() {
  test('a non-fan-out task builds a child at its lineage id', () {
    final useCase = CodecTaskUseCase(runner(), const CodecTask());
    final child = useCase.buildChildTask(
      const CodecIntent(id: 'x'),
      'parent',
      'child',
    );
    expect(child.taskId, 'parent/child');
    expect(child.parentId, 'parent');
    expect(child.childKey, 'child');
    final root = useCase.buildTask(const CodecIntent(id: 'x'));
    expect(root.parentId, isNull);
    expect(root.childKey, isNull);
  });

  test('custom decoders run and preserve typed AppFailure', () {
    final useCase = CodecTaskUseCase(runner(), const CodecTask());
    final task = useCase.buildTask(const CodecIntent(id: 'x'));
    expect(
      task.phases.first.decodeInput(<String, Object?>{'id': 'x'}),
      isA<CodecIntent>(),
    );
    final plan = task.phases.first.decodeOutput(<String, Object?>{'mode': 'r'})
        as StrictPlan;
    expect(plan.mode, 'strict:r');
    expect(task.decodeFinalOutput(<String, Object?>{'value': 'ok'}).value, 'ok');
    expect(
      () => task.decodeFinalOutput(<String, Object?>{}),
      throwsA(isA<AppFailure>()),
    );
    expect(
      () => task.phases.first.decodeInput(<String, Object?>{}),
      throwsA(isA<AppFailure>()),
    );
  });

  test('a dynamic Object? output decodes through the declaration method', () {
    final useCase = DynamicTaskUseCase(
      runner(),
      const DynamicTask(ReceiptCodecRegistry()),
    );
    final task = useCase.buildTask(const CodecIntent(id: 'p1'));
    expect(
      task.decodeFinalOutput(<String, Object?>{'value': 'receipt'}),
      <String, Object?>{'projector': 'p1', 'wire': 'receipt'},
    );
    expect(
      task.phases.first.decodeOutput(<String, Object?>{'value': 'v'}),
      <String, Object?>{'projector': 'p1', 'wire': 'v'},
    );
  });
}
''';

  test(
    'emitted custom codecs, dynamic Object? output and lineage analyze clean '
    'and run',
    () async {
      final fs = InMemoryFileSystem()
        ..seed('pubspec.lock', _coreLock)
        ..seed('lib/codec_task.dart', customCodecFixture);
      final result = await BuildPipeline().run(
        GenerationContext(
          fileSystem: fs,
          store: ContextStore(),
          options: const GenerationOptions(outputDir: 'lib'),
        ),
      );
      expect(
        result.success,
        isTrue,
        reason: 'pipeline commit failed: ${result.commit.conflicts}',
      );
      final codecUseCase = fs.files['lib/codec_task_usecase.dart'];
      final dynamicUseCase = fs.files['lib/dynamic_task_usecase.dart'];
      expect(codecUseCase, isNotNull);
      expect(dynamicUseCase, isNotNull);

      // The emitted code calls the consumer's decoders, not the forced
      // `.fromWire(...).getOrThrow()` default.
      expect(
        codecUseCase,
        contains('decodeFinalOutput: (wire) => decodeStrictReceipt(wire)'),
      );
      expect(
        codecUseCase,
        contains('decodeOutput: (wire) => decodeStrictPlan(wire)'),
      );
      expect(codecUseCase, isNot(contains('CodecIntent.fromWire')));
      // Lineage is emitted for these non-fan-out tasks.
      expect(codecUseCase, contains('buildChildTask'));
      expect(codecUseCase, contains('parentId: parentId,'));
      expect(codecUseCase, contains('childKey: childKey,'));
      expect(dynamicUseCase, contains('buildChildTask'));
      // The Object? output never falls back to `Object?.fromWire(...)`; it
      // decodes through the declaration method resolved from the task input.
      expect(dynamicUseCase, isNot(contains('Object?.fromWire')));
      expect(
        dynamicUseCase,
        contains('_dynamicTask.decodeFinalOutput(input, wire)'),
      );

      final temp = await Directory.systemTemp.createTemp('zcg_dda_codec_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
        'name: zcg_dda_codec_fixture\n'
        'publish_to: none\n'
        'environment:\n  sdk: ^3.9.0\n'
        'dependencies:\n'
        '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        'dev_dependencies:\n'
        '  test: ^1.34.0\n',
      );
      for (final entry in <String, String>{
        'lib/codec_task.dart': fs.files['lib/codec_task.dart']!,
        'lib/codec_task_usecase.dart': codecUseCase!,
        'lib/dynamic_task_usecase.dart': dynamicUseCase!,
        'test/codec_probe_test.dart': customCodecProbe,
      }.entries) {
        final file = File(p.join(temp.path, entry.key));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value);
      }
      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
      final analyze = await Process.run(Platform.resolvedExecutable, <String>[
        'analyze',
        '--fatal-infos',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'emitted custom-codec output does not analyze clean:\n'
            '${analyze.stdout}\n'
            '${analyze.stderr}\n'
            '--- codec use case ---\n$codecUseCase\n'
            '--- dynamic use case ---\n$dynamicUseCase',
      );
      final run = await Process.run(Platform.resolvedExecutable, <String>[
        'test',
        '-j',
        '2',
        'test/codec_probe_test.dart',
      ], workingDirectory: temp.path);
      expect(
        run.exitCode,
        0,
        reason:
            'the emitted custom-codec task does not run:\n'
            '${run.stdout}\n${run.stderr}',
      );
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  test('a literal retry policy is re-emitted const and shares identity with an '
      'equal const (issue #2710)', () async {
    const source = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

/// The backoff strategy the declaration references. A function tear-off is a
/// constant expression, so a policy using it is const-able (issue #2710).
Duration backoffFor(int attempt) => Duration(milliseconds: attempt * 1000);

final class LitInput implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const LitInput(this.id);
  final String id;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};

  @override
  String intentDigest() => ZorphyIntentDigest.compute('LitInput', toWire());

  static ZorphyBoundaryResult<LitInput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final id = wire['id'];
    if (id is! String) {
      return BoundaryErr<LitInput>(
        targetType: 'LitInput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<LitInput>(LitInput(id));
  }
}

final class LitOutput implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const LitOutput(this.v);
  final String v;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'v': v};

  @override
  String intentDigest() => ZorphyIntentDigest.compute('LitOutput', toWire());

  static ZorphyBoundaryResult<LitOutput> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) {
    final v = wire['v'];
    if (v is! String) {
      return BoundaryErr<LitOutput>(
        targetType: 'LitOutput',
        violations: const <FieldViolation>[],
      );
    }
    return BoundaryOk<LitOutput>(LitOutput(v));
  }
}

@ZfaDurableTask(
  name: 'LiteralPolicy',
  version: 1,
  identity: [#id],
  retryPolicy: ZfaTaskRetryPolicy(
    maxAttempts: 3,
    backoff: backoffFor,
    maxDelay: Duration(seconds: 5),
    jitter: 0.25,
  ),
)
class LiteralPolicy {
  const LiteralPolicy();

  @ZfaPhase(name: 'go')
  Future<Result<LitOutput, AppFailure>> go(
    LitInput input,
    ZfaPhaseRuntime runtime,
  ) async => Result<LitOutput, AppFailure>.ok(LitOutput(input.id));
}
''';

    const origin = 'lib/literal_policy.dart';
    final useCase = emitDurableSource(source, origin: origin);
    // The emitter must re-emit a fully literal policy as a const invocation
    // so Dart const canonicalization shares it with an equal const; before
    // the fix this is the non-const emission from issue #2710.
    expect(
      useCase,
      contains('const ZfaTaskRetryPolicy('),
      reason: 'a literal retry policy must be re-emitted const, got:\n$useCase',
    );

    // Runtime proof: the generated task's policy IS the shared const object
    // (identity), not a fresh equal instance — the exact assertion the
    // issue reports failing.
    const identityTest = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zcg_dda_durable_fixture/literal_policy.dart';
import 'package:zcg_dda_durable_fixture/literal_policy_usecase.dart';

void main() {
  test('a literal retry policy shares identity with an equal const', () {
    final runner = ZfaTaskRunner(
      storage: InMemoryTaskStorage(),
      ownerId: 'literal-policy',
    );
    final useCase = LiteralPolicyUseCase(runner, const LiteralPolicy());
    final task = useCase.buildTask(const LitInput('x'));
    const shared = ZfaTaskRetryPolicy(
      maxAttempts: 3,
      backoff: backoffFor,
      maxDelay: Duration(seconds: 5),
      jitter: 0.25,
    );
    expect(task.retryPolicy, shared);
  });
}
''';

    final temp = await Directory.systemTemp.createTemp('zcg_dda_literal_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zcg_dda_durable_fixture\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
    for (final entry in <String, String>{
      'lib/literal_policy.dart': source,
      'lib/literal_policy_usecase.dart': useCase,
      'test/literal_identity_test.dart': identityTest,
    }.entries) {
      final file = File(p.join(temp.path, entry.key));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(entry.value);
    }
    final get = await Process.run(Platform.resolvedExecutable, <String>[
      'pub',
      'get',
    ], workingDirectory: temp.path);
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');
    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted literal-policy use case does not analyze clean:\n'
          '${analyze.stdout}\n'
          '${analyze.stderr}\n'
          '--- emitted use case ---\n$useCase',
    );
    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'test',
      '-j',
      '2',
      'test/literal_identity_test.dart',
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason:
          'the literal retry policy does not share identity with the const:\n'
          '${run.stdout}\n${run.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// `rootUri` is commonly relative (`../../.pub-cache/hosted/pub.dev/...`),
/// resolved against the config file's directory, so a relative URI is joined
/// to [config].parent before it is probed on disk.
Directory? _zuraffaCorePackageRoot(File config) {
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      final uri = entry['rootUri'] as String?;
      if (uri == null) return null;
      final resolved = uri.startsWith('file://')
          ? uri.substring('file://'.length)
          : p.normalize(p.join(config.parent.path, uri));
      final dir = Directory(resolved);
      return dir.existsSync() ? dir : null;
    }
  }
  return null;
}
