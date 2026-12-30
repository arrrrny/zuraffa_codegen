import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/repository_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/service_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';

import '../../../support/zuraffa_core_gate.dart';

/// Generation context the datasource plugin plans against (in-memory fs),
/// seeded with the consumer's `pubspec.lock` so `lockedCoreVersion` is set and
/// the allocator remaps the zorphy annotation surface to the core barrel.
/// Production generation always locks the core; an unlocked context would
/// emit a redundant direct `zorphy_annotation` import and fail the clean gate.
GenerationContext _datasourceContext() {
  final fs = InMemoryFileSystem()
    ..seed(
      'pubspec.lock',
      'packages:\n  zuraffa_core:\n    version: ${zuraffaCoreVersion()}\n',
    );
  return GenerationContext.create(fileSystem: fs);
}

/// Golden pins for the use-case and service emitters (review finding on #55).
///
/// The per-factory tests only `contains(...)`-match fragments, so a body that
/// references non-existent members (`intent.toEntity()`, `.current(...)`) or an
/// `async` modifier on a non-`Future` return still passed green. These goldens
/// pin the exact emitted bytes, so any regression in the body shape fails here.
/// The structural compiles-clean gate lives in
/// `test/plugins/emitted_dart_validity_test.dart`.
String emit(Spec spec) => CodeBuilderFactory.emit(spec);

/// The SDK floor the throwaway compile package declares, read from this
/// repository's own `pubspec.yaml` so it cannot rot on the next bump.
String repoSdkConstraint() {
  final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  return (pubspec['environment'] as YamlMap)['sdk'] as String;
}

void main() {
  group('UseCaseFactory golden emission', () {
    test('a use case emits a compiling async stub body on the v8 base', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class AddToCart extends ZfaUseCase<AddToCartIntent, Cart> {
  AddToCart(this._cartRepository);

  final CartRepository _cartRepository;

  @override
  Future<Cart> execute(AddToCartIntent intent, ZfaContext ctx) async {
    final _ = _cartRepository;
    throw UnimplementedError('wire the AddToCartIntent use case body');
  }
}
''');
    });

    test(
      'a watch use case emits a non-async Stream execute on the v8 base',
      () {
        final out = emit(
          UseCaseFactory.useCase(
            name: 'WatchCart',
            outputType: 'Cart',
            intentType: 'WatchCartIntent',
            kind: UseCaseKind.watch,
            dependencies: const [],
          ),
        );
        expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class WatchCart extends ZfaStreamUseCase<WatchCartIntent, Cart> {
  WatchCart();

  @override
  Stream<Cart> execute(WatchCartIntent intent, ZfaContext ctx) {
    throw UnimplementedError('wire the WatchCartIntent use case body');
  }
}
''');
      },
    );
  });

  group('ServiceFactory golden emission', () {
    test('a provider maps future and stream errors into AppFailure', () {
      final out = emit(
        ServiceFactory.provider('Camera', 'Camera', [
          ServiceMethodSpec(
            name: 'capture',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.future,
          ),
          ServiceMethodSpec(
            name: 'observe',
            inputs: [const PatternField(name: 'photoId', type: 'String')],
            outputType: 'Photo',
            kind: ServiceReturnKind.stream,
          ),
        ]),
      );
      expect(out, r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class CameraCameraProvider implements CameraService {
  CameraCameraProvider(this.backend);

  final CameraBackend backend;

  @override
  Future<Result<Photo, AppFailure>> capture(
    String photoId,
    ZfaContext ctx,
  ) async {
    ctx.throwIfCancelled();
    try {
      final value = await backend.capture(photoId);
      return Result.ok(value);
    } on Object catch (error, stackTrace) {
      return Result.err(_failure(error, stackTrace));
    }
  }

  @override
  Stream<Result<Photo, AppFailure>> observe(String photoId, ZfaContext ctx) {
    ctx.throwIfCancelled();
    try {
      return backend.observe(photoId);
    } on Object catch (error, stackTrace) {
      return Stream.error(_failure(error, stackTrace));
    }
  }

  AppFailure _failure(Object error, StackTrace stackTrace) {
    return AppFailure.from(error, stackTrace);
  }
}
''');
    });
  });

  group('emitted factory output compiles clean', () {
    late Directory temp;

    setUp(
      () => temp = Directory.systemTemp.createTempSync('zcg_factory_golden_'),
    );
    tearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    test(
      'the emitted service provider analyzes clean against the real kernel',
      () async {
        final coreRoot = zuraffaCorePackageRoot();
        if (coreRoot == null) {
          markTestSkipped(
            'zuraffa_core package root not resolvable from '
            'package_config.json: the compiles-clean golden needs the '
            'resolved dependency',
          );
          return;
        }

        final provider = emit(
          ServiceFactory.provider('Camera', 'Camera', [
            ServiceMethodSpec(
              name: 'capture',
              inputs: [const PatternField(name: 'photoId', type: 'String')],
              outputType: 'Photo',
              kind: ServiceReturnKind.future,
            ),
            ServiceMethodSpec(
              name: 'observe',
              inputs: [const PatternField(name: 'photoId', type: 'String')],
              outputType: 'Photo',
              kind: ServiceReturnKind.stream,
            ),
          ]),
        );
        final withSupport = provider.replaceFirst(
          "import 'package:zuraffa_core/zuraffa_core.dart';",
          "import 'package:zuraffa_core/zuraffa_core.dart';\n\n"
              "import 'support.dart';",
        );
        expect(withSupport, contains("import 'support.dart';"));

        File('${temp.path}/pubspec.yaml').writeAsStringSync(
          'name: zcg_factory_golden\n'
          'environment:\n'
          '  sdk: ${repoSdkConstraint()}\n'
          'dependencies:\n'
          '  zuraffa_core:\n'
          '    path: ${coreRoot.path}\n',
        );
        Directory('${temp.path}/lib').createSync();
        File('${temp.path}/lib/support.dart').writeAsStringSync(r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class Photo {
  const Photo(this.id);

  final String id;
}

abstract interface class CameraService {
  Future<Result<Photo, AppFailure>> capture(String photoId, ZfaContext ctx);

  Stream<Result<Photo, AppFailure>> observe(String photoId, ZfaContext ctx);
}

abstract interface class CameraBackend {
  Future<Photo> capture(String photoId);

  Stream<Result<Photo, AppFailure>> observe(String photoId);
}
''');
        File('${temp.path}/lib/provider.dart').writeAsStringSync(withSupport);

        final get = await Process.run(Platform.resolvedExecutable, <String>[
          'pub',
          'get',
        ], workingDirectory: temp.path);
        expect(
          get.exitCode,
          0,
          reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
        );

        final analyze = await Process.run(Platform.resolvedExecutable, <String>[
          'analyze',
          '--fatal-infos',
        ], workingDirectory: temp.path);
        expect(
          analyze.exitCode,
          0,
          reason:
              'dart analyze --fatal-infos rejected the emitted provider:\n'
              '${analyze.stdout}\n${analyze.stderr}',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    test('the emitted repository data source analyzes clean against the real '
        'kernel', () async {
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from '
          'package_config.json: the compiles-clean golden needs the '
          'resolved dependency',
        );
        return;
      }

      final contract = emit(
        RepositoryFactory.repositoryInterface(
          'User',
          coreVersion: zuraffaCoreVersion(),
        ),
      );
      // Regression (review of #2380): compile DataSourcePlugin's ACTUAL emitted
      // library, not the bare Class with a colocated support.dart that defined
      // the backend. The real library names `<Mechanism>Backend` with no URI,
      // so it must import the backend to compile standalone.
      final plugin = DataSourcePlugin(
        dataSources: [
          const DataSourceSpec(entityType: 'User', mechanism: 'Remote'),
        ],
      );
      final ops = (await plugin.plan(_datasourceContext())).operations;
      final emitted = ops
          .firstWhere((o) => o.path.endsWith('remote_user_data_source.dart'))
          .content;
      expect(
        emitted,
        isNotNull,
        reason: 'the plugin must emit the remote data source',
      );
      expect(
        emitted,
        contains("import '../backends/remote_backend.dart';"),
        reason:
            'the emitted data-source library must import the consumer '
            'backend so it compiles standalone',
      );

      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_factory_golden\n'
        'environment:\n'
        '  sdk: ${repoSdkConstraint()}\n'
        'dependencies:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n',
      );
      Directory('${temp.path}/lib/src/domain/entities/user')
          .createSync(recursive: true);
      Directory('${temp.path}/lib/src/domain/repositories')
          .createSync(recursive: true);
      Directory('${temp.path}/lib/src/data/backends')
          .createSync(recursive: true);
      Directory('${temp.path}/lib/src/data/datasources')
          .createSync(recursive: true);

      // The consumer's entity (real Zorphy v3 boundary shape).
      File('${temp.path}/lib/src/domain/entities/user/user.dart')
          .writeAsStringSync(r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class User implements ZorphyEntityBase<String> {
  const User(this.id);

  final String id;

  // Real Zorphy v3 signature: `fromWire` answers a `ZorphyBoundaryResult`, not
  // the entity. The pre-fix emitter returned that result raw and did not
  // compile against this fake (issue #2152); the fake mirrors the generated
  // signature so the compile gate sees the real boundary shape.
  static ZorphyBoundaryResult<User> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) => BoundaryOk(User(raw['id']! as String));

  // `zorphy_annotation` 3.7.0 narrowed `ZorphyPolymorphicBase.toWire` to carry
  // the recursion policy across a generic hop, and made it return the wire map
  // rather than `Object?`.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) => {
    'id': id,
  };
}
''');

      // The consumer's app-authored backend, at the convention path the
      // generated data source imports (`lib/src/data/backends/remote_backend.dart`).
      File('${temp.path}/lib/src/data/backends/remote_backend.dart')
          .writeAsStringSync(r'''
import 'package:zuraffa_core/zuraffa_core.dart';

import '../../domain/entities/user/user.dart';

final class RemoteBackend {
  Future<Map<String, Object?>> read(String path) async => {'id': 'u1'};

  Future<List<Map<String, Object?>>> query(ZfaQuery<User> query) async =>
      const [];

  Stream<List<Map<String, Object?>>> watch(ZfaQuery<User> query) =>
      const Stream.empty();

  Future<Map<String, Object?>> write(Object? wire) async => {'id': 'u1'};

  Future<Map<String, Object?>> patch(String id, ZorphyPatch<User> delta) async =>
      {'id': id};

  Future<Map<String, Object?>?> compareAndSet(
    String id,
    bool Function(User? current) predicate,
    User Function(User? current) next,
  ) async =>
      {'id': id};

  Future<void> delete(String id) async {}

  Future<void> dispose() async {}
}
''');

      // The consumer's repository contract (emitted; it carries the kernel
      // import and references `User`, so the entity import is prepended).
      File(
        '${temp.path}/lib/src/domain/repositories/user_repository.dart',
      ).writeAsStringSync("import '../entities/user/user.dart';\n\n$contract");

      // The REAL emitted DataSourcePlugin library, verbatim — the emitter's
      // imports must make it compile standalone (backend import included).
      File('${temp.path}/lib/src/data/datasources/remote_user_data_source.dart')
          .writeAsStringSync(emitted!);

      final get = await Process.run(Platform.resolvedExecutable, <String>[
        'pub',
        'get',
      ], workingDirectory: temp.path);
      expect(
        get.exitCode,
        0,
        reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
      );

      final analyze = await Process.run(Platform.resolvedExecutable, <String>[
        'analyze',
        '--fatal-infos',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason:
            'dart analyze --fatal-infos rejected the emitted repository '
            'data source:\n${analyze.stdout}\n${analyze.stderr}',
      );
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
