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

import '../../../support/zuraffa_core_gate.dart';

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
      final dataSource = emit(
        RepositoryFactory.dataSource(
          'User',
          'Remote',
          coreVersion: zuraffaCoreVersion(),
        ),
      );
      // The hand-written `User` double below decodes through the zorphy boundary
      // result (the real zorphy convention the datasource factory body unwraps
      // with `.getOrThrow`), so the fixture needs the zorphy annotation package.
      // A plain dependency (not a path override): zuraffa_core pins
      // `zorphy_annotation ^3.11.8` and the resolved 3.3.x path copy cannot
      // satisfy it.
      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_factory_golden\n'
        'environment:\n'
        '  sdk: ${repoSdkConstraint()}\n'
        'dependencies:\n'
        '  zuraffa_core:\n'
        '    path: ${coreRoot.path}\n'
        '  zorphy_annotation: ^3.11.8\n',
      );
      Directory('${temp.path}/lib').createSync();
      File('${temp.path}/lib/support.dart').writeAsStringSync(r'''
import 'package:zuraffa_core/zuraffa_core.dart';

final class User implements ZorphyEntityBase<String> {
  const User(this.id);

  final String id;

  // Real zorphy entities decode through a boundary result; the datasource
  // factory body unwraps it with `.getOrThrow`, so the double matches that
  // convention (zuraffa_codegen#2476).
  static ZorphyBoundaryResult<User> fromWire(Object? raw) =>
      BoundaryOk(User((raw as Map)['id'] as String));

  // `zorphy_annotation` 3.7.0 narrowed `ZorphyPolymorphicBase.toWire` to carry
  // the recursion policy across a generic hop, and made it return the wire map
  // rather than `Object?`.
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) => {
    'id': id,
  };
}

final class RemoteBackend {
  Future<Object?> read(String path) async => null;

  Future<List<Object?>> query(ZfaQuery<User> query) async => const [];

  Stream<List<Object?>> watch(ZfaQuery<User> query) => const Stream.empty();

  Future<Object?> write(Object? wire) async => wire;

  Future<Object?> patch(String id, ZorphyPatch<User> delta) async => null;

  Future<Object?> compareAndSet(
    String id,
    bool Function(User? current) predicate,
    User Function(User? current) next,
  ) async => null;

  Future<void> delete(String id) async {}

  Future<void> dispose() async {}
}
''');
      File('${temp.path}/lib/user_repository.dart')
          .writeAsStringSync("import 'support.dart';\n\n$contract");
      File('${temp.path}/lib/remote_user_data_source.dart').writeAsStringSync(
        "import 'support.dart';\nimport 'user_repository.dart';\n\n"
        '$dataSource',
      );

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
