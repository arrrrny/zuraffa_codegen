import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';

import '../../../support/zuraffa_core_gate.dart';
import 'locked_zorphy_annotation.dart';
import '../../../support/sibling_package_guard.dart';

/// Runtime gate for the fan-out modes (#1400).
///
/// The factory suite pins what the emitter *says*; this gate writes the real
/// output of every mode into a throwaway package, resolves the actual kernel,
/// analyzes it, and RUNS it against a fake phase runtime: the pool bound, the
/// child-order determinism and the partial-failure maps are observed, not
/// string-matched.
void main() {
  test('fan-out modes behave as emitted', () async {
    final coreRoot = requireSiblingPackageOrFailInCi('zuraffa_core');
    if (coreRoot == null) return;
    final zorphyRoot = requireSiblingPackageOrFailInCi('zorphy_annotation');
    if (zorphyRoot == null) return;

    const package = 'zcg_fan_out_runtime';
    const shipUri = 'package:$package/ship.dart';
    const typeImports = <String, String>{
      'ShipIntent': shipUri,
      'ShipReceipt': shipUri,
      'ShipLineIntent': shipUri,
      'ShipLineReceipt': shipUri,
      'ShippingRepository': shipUri,
    };

    String emit({
      required String name,
      required String executeMethod,
      required DurableFanOut fanOut,
    }) => CodeBuilderFactory.emit(
      DurableUseCaseFactory.durableUseCase(
        name: name,
        inputType: 'ShipIntent',
        outputType: 'ShipReceipt',
        version: 1,
        identityFields: const ['id'],
        dependencies: const ['ShippingRepository'],
        typeImports: typeImports,
        phases: [
          DurablePhase(
            name: 'fanOut',
            inputType: 'ShipIntent',
            outputType: 'ShipReceipt',
            serviceField: '_shippingRepository',
            executeMethod: executeMethod,
            fanOut: fanOut,
          ),
        ],
        coreVersion: zuraffaCoreVersion(),
      ),
    );

    const childMapMethod = 'shipEachTask';
    const childInputType = 'ShipLineIntent';
    const childOutputType = 'ShipLineReceipt';
    final files = <String, String>{
      'lib/ship.dart': _shipLibrary,
      'lib/ship_bounded_usecase.dart': emit(
        name: 'ShipBounded',
        executeMethod: 'shipEach',
        fanOut: const DurableFanOut(
          childMapMethod: childMapMethod,
          childInputType: childInputType,
          childOutputType: childOutputType,
          concurrency: 2,
        ),
      ),
      'lib/ship_partial_usecase.dart': emit(
        name: 'ShipPartial',
        executeMethod: 'shipEachPartial',
        fanOut: const DurableFanOut(
          childMapMethod: childMapMethod,
          childInputType: childInputType,
          childOutputType: childOutputType,
          partialFailures: true,
        ),
      ),
      'lib/ship_partial_bounded_usecase.dart': emit(
        name: 'ShipPartialBounded',
        executeMethod: 'shipEachPartial',
        fanOut: const DurableFanOut(
          childMapMethod: childMapMethod,
          childInputType: childInputType,
          childOutputType: childOutputType,
          concurrency: 2,
          partialFailures: true,
        ),
      ),
      'lib/ship_seq_usecase.dart': emit(
        name: 'ShipSeq',
        executeMethod: 'shipEach',
        fanOut: const DurableFanOut(
          childMapMethod: childMapMethod,
          childInputType: childInputType,
          childOutputType: childOutputType,
        ),
      ),
      'test/fan_out_runtime_test.dart': _runtimeTest,
    };
    // The emitted code is only worth running if it carries the modes.
    expect(files['lib/ship_bounded_usecase.dart'], contains('ZfaPool(2)'));
    expect(
      files['lib/ship_partial_usecase.dart'],
      contains('final failed = <String, AppFailure>{};'),
    );
    expect(
      files['lib/ship_partial_bounded_usecase.dart'],
      contains('ZfaPool(2)'),
    );

    final temp = await Directory.systemTemp.createTemp('zcg_fan_out_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    File(p.join(temp.path, 'pubspec.yaml')).writeAsStringSync(
      'name: $package\n'
      'publish_to: none\n'
      'environment:\n  sdk: ^3.9.0\n'
      'dependencies:\n'
      '  zorphy_annotation: ${lockedZorphyAnnotation()}\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n'
      'dev_dependencies:\n'
      '  test: ^1.34.0\n',
    );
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

    final analyze = await Process.run(Platform.resolvedExecutable, <String>[
      'analyze',
      '--fatal-infos',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted fan-out code does not analyze clean:\n'
          '${analyze.stdout}\n${analyze.stderr}',
    );

    final run = await Process.run(Platform.resolvedExecutable, <String>[
      'test',
      '-j',
      '2',
      'test/fan_out_runtime_test.dart',
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted fan-out modes do not behave as specified:\n'
          '${run.stdout}\n${run.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 8)));
}

/// The annotated library every emitted use case imports: the wire types, the
/// phase service, and the child-task declaration.
const _shipLibrary = r'''
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

final class ShipIntent
    implements ZorphyIntentBase, ZorphyIntentDigestible, ZorphyBoundedWireEncodable {
  const ShipIntent(this.id);

  final String id;

  @override
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};

  @override
  String intentDigest() => ZorphyIntentDigest.compute('ShipIntent', toWire());

  static ZorphyBoundaryResult<ShipIntent> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<ShipIntent>(ShipIntent(wire['id']! as String));
}

final class ShipReceipt {
  const ShipReceipt(this.shipped);

  final int shipped;

  Map<String, Object?> toWire() => <String, Object?>{'shipped': shipped};

  static ZorphyBoundaryResult<ShipReceipt> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<ShipReceipt>(ShipReceipt(wire['shipped']! as int));
}

final class ShipLineIntent {
  const ShipLineIntent(this.key);

  final String key;

  Map<String, Object?> toWire() => <String, Object?>{'key': key};

  static ZorphyBoundaryResult<ShipLineIntent> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<ShipLineIntent>(ShipLineIntent(wire['key']! as String));
}

final class ShipLineReceipt {
  const ShipLineReceipt(this.key);

  final String key;

  Map<String, Object?> toWire() => <String, Object?>{'key': key};

  static ZorphyBoundaryResult<ShipLineReceipt> fromWire(
    Map<String, Object?> wire, {
    required ZorphyWireMode mode,
  }) => BoundaryOk<ShipLineReceipt>(ShipLineReceipt(wire['key']! as String));
}

ZfaTask<ShipLineIntent, ShipLineReceipt> _childTask(String key) => ZfaTask(
  name: 'ShipLine',
  version: 1,
  input: ShipLineIntent(key),
  extractIdentity: (input) => <String, Object?>{'key': input.key},
  encodeInitialInput: (input) => input.toWire(),
  decodeFinalOutput: (wire) =>
      ShipLineReceipt.fromWire(wire, mode: ZorphyWireMode.strict).getOrThrow(),
  phases: const <ZfaTaskPhase<Object?, Object?>>[],
);

final class ShippingRepository {
  ShippingRepository({required this.childCount});

  final int childCount;
  Map<String, ShipLineReceipt>? committed;
  Map<String, AppFailure>? failed;

  static List<String> keys(int count) => <String>[
    for (var index = 0; index < count; index++) 'child-$index',
  ];

  Map<String, ZfaTask<ShipLineIntent, ShipLineReceipt>> shipEachTask(
    ShipIntent input,
  ) => <String, ZfaTask<ShipLineIntent, ShipLineReceipt>>{
    for (final key in keys(childCount)) key: _childTask(key),
  };

  Future<Result<ShipReceipt, AppFailure>> shipEach(
    ShipIntent input,
    Map<String, ShipLineReceipt> committed,
    ZfaPhaseRuntime runtime,
  ) async {
    this.committed = committed;
    return Result<ShipReceipt, AppFailure>.ok(ShipReceipt(committed.length));
  }

  Future<Result<ShipReceipt, AppFailure>> shipEachPartial(
    ShipIntent input,
    Map<String, ShipLineReceipt> committed,
    Map<String, AppFailure> failed,
    ZfaPhaseRuntime runtime,
  ) async {
    this.committed = committed;
    this.failed = failed;
    return Result<ShipReceipt, AppFailure>.ok(
      ShipReceipt(committed.length - failed.length),
    );
  }
}
''';

/// The test the temp package runs: it drives each emitted phase's execute
/// closure with a fake runtime, so the pool bound and the maps are observed.
const _runtimeTest = r'''
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zcg_fan_out_runtime/ship.dart';
import 'package:zcg_fan_out_runtime/ship_bounded_usecase.dart';
import 'package:zcg_fan_out_runtime/ship_partial_bounded_usecase.dart';
import 'package:zcg_fan_out_runtime/ship_partial_usecase.dart';
import 'package:zcg_fan_out_runtime/ship_seq_usecase.dart';

final class _FakeRuntime implements ZfaPhaseRuntime {
  _FakeRuntime(this.answers, {this.delayFor});

  final Map<String, Result<ShipLineReceipt, AppFailure>> answers;
  final Duration Function(String key)? delayFor;
  int _active = 0;
  int maxActive = 0;
  final List<String> started = <String>[];

  @override
  Future<Result<O, AppFailure>> childTask<I, O>({
    required String childKey,
    required ZfaTask<I, O> Function(String parentId, String childKey) build,
  }) async {
    started.add(childKey);
    final child = build('parent', childKey);
    expect(child.parentId, 'parent');
    expect(child.childKey, childKey);
    _active++;
    if (_active > maxActive) maxActive = _active;
    await Future<void>.delayed(
      delayFor?.call(childKey) ?? const Duration(milliseconds: 15),
    );
    _active--;
    return answers[childKey]! as Result<O, AppFailure>;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

ZfaTaskRunner _runner() =>
    ZfaTaskRunner(storage: InMemoryTaskStorage(), ownerId: 'fanout-test');

AppFailure _failure(String message) => AppFailure.unexpected(message: message);

Result<ShipLineReceipt, AppFailure> _ok(String key) =>
    Result<ShipLineReceipt, AppFailure>.ok(ShipLineReceipt(key));

void main() {
  test('bounded fan-out runs at most N children, settled in child order',
      () async {
    final repository = ShippingRepository(childCount: 5);
    final useCase = ShipBoundedUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(<String, Result<ShipLineReceipt, AppFailure>>{
      for (final key in ShippingRepository.keys(5)) key: _ok(key),
    });

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.isOk, isTrue, reason: '${outcome.errorOrNull}');
    expect(runtime.maxActive, 2);
    expect(repository.committed!.keys, ShippingRepository.keys(5));
  });

  test('fail-fast reports the first failure in child order', () async {
    final repository = ShippingRepository(childCount: 4);
    final useCase = ShipBoundedUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(
      <String, Result<ShipLineReceipt, AppFailure>>{
        'child-0': _ok('child-0'),
        'child-1': Result<ShipLineReceipt, AppFailure>.err(_failure('first')),
        'child-2': _ok('child-2'),
        'child-3': Result<ShipLineReceipt, AppFailure>.err(_failure('second')),
      },
      // child-3 finishes long before child-1: the verdict must still be the
      // first failure in child order, never the first one to complete.
      delayFor: (key) => key == 'child-1'
          ? const Duration(milliseconds: 60)
          : const Duration(milliseconds: 5),
    );

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.errorOrNull?.message, 'first');
    expect(repository.committed, isNull);
  });

  test('bounded fail-fast stops admitting after the first failure', () async {
    final repository = ShippingRepository(childCount: 5);
    final useCase = ShipBoundedUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(<String, Result<ShipLineReceipt, AppFailure>>{
      'child-0': Result<ShipLineReceipt, AppFailure>.err(_failure('stop')),
      for (final key in ShippingRepository.keys(5).skip(1)) key: _ok(key),
    });

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.errorOrNull?.message, 'stop');
    expect(repository.committed, isNull);
    // Only the initial window was admitted: after child-0 failed, child-1
    // drained through pool.close() and no later child ever started.
    expect(runtime.started, <String>['child-0', 'child-1']);
  });

  test('partial failures complete siblings and hand both maps', () async {
    final repository = ShippingRepository(childCount: 4);
    final useCase = ShipPartialUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(<String, Result<ShipLineReceipt, AppFailure>>{
      'child-0': _ok('child-0'),
      'child-1': Result<ShipLineReceipt, AppFailure>.err(_failure('bad')),
      'child-2': _ok('child-2'),
      'child-3': _ok('child-3'),
    });

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.isOk, isTrue, reason: '${outcome.errorOrNull}');
    expect(runtime.maxActive, 1);
    expect(runtime.started, ShippingRepository.keys(4));
    expect(repository.committed!.keys, <String>['child-0', 'child-2', 'child-3']);
    expect(repository.failed!.keys, <String>['child-1']);
    expect(repository.failed!['child-1']!.message, 'bad');
  });

  test('bounded partial failures keep the pool bound and both maps', () async {
    final repository = ShippingRepository(childCount: 5);
    final useCase = ShipPartialBoundedUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(<String, Result<ShipLineReceipt, AppFailure>>{
      for (final key in ShippingRepository.keys(5))
        key: key == 'child-2'
            ? Result<ShipLineReceipt, AppFailure>.err(_failure('bad'))
            : _ok(key),
    });

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.isOk, isTrue, reason: '${outcome.errorOrNull}');
    expect(runtime.maxActive, 2);
    expect(
      repository.committed!.keys,
      <String>['child-0', 'child-1', 'child-3', 'child-4'],
    );
    expect(repository.failed!.keys, <String>['child-2']);
  });

  test('sequential fan-out (the default) runs every child and commits in order',
      () async {
    // The hardened sequential emission is the default; it must compile and run
    // and commit every child (issue #2212).
    final repository = ShippingRepository(childCount: 4);
    final useCase = ShipSeqUseCase(_runner(), repository);
    final task = useCase.buildTask(const ShipIntent('root'));
    final runtime = _FakeRuntime(<String, Result<ShipLineReceipt, AppFailure>>{
      for (final key in ShippingRepository.keys(4)) key: _ok(key),
    });

    final outcome = await task.phases.first.execute(
      const ShipIntent('root'),
      runtime,
    );

    expect(outcome.isOk, isTrue, reason: '${outcome.errorOrNull}');
    expect(repository.committed!.keys, ShippingRepository.keys(4));
  });
}
''';
