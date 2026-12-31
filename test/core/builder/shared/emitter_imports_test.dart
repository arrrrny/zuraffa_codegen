import 'dart:convert';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/emitter_imports.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// Pins the axis emitters' import resolution (zuraffa_codegen#2476): every
/// app-defined type a generated class names must carry the import it needs —
/// relative for a same-package type, `package:` for a dependency, the
/// conventional home when the graph does not declare the type yet — and fail
/// closed instead of emitting an uncompilable import. Also pins the
/// `zorphy_annotation` strip in [emitEmitterClass] at the dev.62 floor.
void main() {
  late Directory consumer;

  setUp(() {
    consumer = Directory.systemTemp.createTempSync('zfa_emitter_imports_');
    _write(consumer, 'pubspec.yaml', 'name: shop_app\n');
    // The root package entry is what maps lib/ files onto package: URIs.
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
        ],
      }),
    );
  });

  tearDown(() => consumer.deleteSync(recursive: true));

  Future<Map<String, String>> resolveImports(
    List<String> typeNames, {
    Map<String, String> conventional = const <String, String>{},
    String emittingDir = 'src/data/providers',
  }) => resolveEmitterImports(
    root: consumer.path,
    packageName: 'shop_app',
    emittingDirRelativeToLib: emittingDir,
    typeNames: typeNames,
    conventionalRelativeFiles: conventional,
  );

  test('a same-package type resolves to a relative import from the emitting '
      'dir', () async {
    _write(
      consumer,
      'lib/src/domain/entity/photo.dart',
      'final class Photo {}\n',
    );

    final imports = await resolveImports(['Photo']);

    expect(imports, {'Photo': '../../domain/entity/photo.dart'});
  });

  test('a dependency type resolves to its package: URI unchanged', () async {
    final dependency = Directory.systemTemp.createTempSync('zfa_emitter_dep_');
    addTearDown(() => dependency.deleteSync(recursive: true));
    _write(
      dependency,
      'lib/src/domain/entities/store_product.dart',
      'final class StoreProduct {}\n',
    );
    _write(
      consumer,
      '.dart_tool/package_config.json',
      const JsonEncoder.withIndent('  ').convert({
        'configVersion': 2,
        'packages': [
          {'name': 'shop_app', 'rootUri': '../', 'packageUri': 'lib/'},
          {
            'name': 'commerce',
            'rootUri': p.toUri(dependency.path).toString(),
            'packageUri': 'lib/',
          },
        ],
      }),
    );

    final imports = await resolveImports(['StoreProduct']);

    expect(imports, {
      'StoreProduct': 'package:commerce/src/domain/entities/store_product.dart',
    });
  });

  test('a type the graph does not declare falls back to its conventional '
      'home', () async {
    // The capability contract is generated in the same run, so it is absent
    // while planning: the emitter must import the repository plugin's usual
    // home for it (zuraffa_codegen#2476).
    final imports = await resolveImports(
      ['CameraService'],
      conventional: {
        'CameraService': 'src/domain/services/camera_service.dart',
      },
    );

    expect(imports, {
      'CameraService': '../../domain/services/camera_service.dart',
    });
  });

  test('an ambiguous type throws ZfaMisuseError instead of guessing', () async {
    _write(consumer, 'lib/src/a/product.dart', 'final class Product {}\n');
    _write(consumer, 'lib/src/b/product.dart', 'final class Product {}\n');

    await expectLater(
      resolveImports(['Product']),
      throwsA(
        isA<ZfaMisuseError>().having(
          (error) => error.message,
          'message',
          contains('ambiguous'),
        ),
      ),
    );
  });

  test('a type that resolves to nothing and has no conventional home throws '
      'ZfaMisuseError with a fix hint', () async {
    await expectLater(
      resolveImports(['NotDeclaredAnywhere']),
      throwsA(
        isA<ZfaMisuseError>()
            .having(
              (error) => error.message,
              'message',
              contains('cannot resolve "NotDeclaredAnywhere"'),
            )
            .having(
              (error) => error.fixHint,
              'fixHint',
              contains('declare "NotDeclaredAnywhere" in the app'),
            ),
      ),
    );
  });

  test('emitEmitterClass strips the redundant zorphy_annotation import at the '
      'dev.62 floor', () {
    final emitted = emitEmitterClass(
      _providerClass(),
      ['AvFoundationBackend'],
      {'AvFoundationBackend': '../backends/avfoundation_backend.dart'},
      coreVersion: '8.0.0-dev.62',
    );

    expect(
      emitted,
      contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
    );
    expect(
      emitted,
      isNot(
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      ),
    );
  });

  test('emitEmitterClass keeps the zorphy_annotation import below the dev.62 '
      'floor', () {
    final emitted = emitEmitterClass(
      _providerClass(),
      ['AvFoundationBackend'],
      {'AvFoundationBackend': '../backends/avfoundation_backend.dart'},
      coreVersion: '8.0.0-dev.61',
    );

    expect(
      emitted,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
    );
  });

  test('emitEmitterClass keeps the zorphy_annotation import without a core '
      'version', () {
    final emitted = emitEmitterClass(
      _providerClass(),
      ['AvFoundationBackend'],
      {'AvFoundationBackend': '../backends/avfoundation_backend.dart'},
    );

    expect(
      emitted,
      contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
    );
  });
}

/// The emitted provider class: it names the driver backend and carries the
/// `ZorphyPatch` annotation the allocator maps to `package:zorphy_annotation`.
Class _providerClass() => Class(
  (c) => c
    ..name = 'AvFoundationCameraProvider'
    ..modifier = ClassModifier.final$
    ..annotations.add(
      refer('ZorphyPatch', 'package:zorphy_annotation/zorphy_annotation.dart'),
    )
    ..fields.add(
      Field(
        (f) => f
          ..name = 'backend'
          ..modifier = FieldModifier.final$
          ..type = refer('AvFoundationBackend'),
      ),
    ),
);

void _write(Directory root, String path, String content) {
  final file = File(p.join(root.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}
