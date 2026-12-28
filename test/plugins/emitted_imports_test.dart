import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/verify_command.dart'
    show resolveDartExecutable;
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/naming.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/repository/repository_plugin.dart';

import '../support/zuraffa_core_gate.dart';

/// **W1 — emitted app-level libraries carry their own imports (zuraffa_codegen#121).**
///
/// Every app-level emitter used to write a library with no `import` directive:
/// `CodeBuilderFactory.emit` built a `DartEmitter` with the default
/// `Allocator.none`, so the `url`-bearing references the factories attach were
/// never collected into directives and the output was an uncompilable fragment
/// (`Result`, `ZfaContext`, `ZfaQuery`, `ZorphyPatch`, the entity — all
/// unresolved). The old `emitted_dart_validity_test.dart` checked AST shapes
/// instead of analysing, so the defect stayed green; that workaround was the
/// bug.
///
/// This gate emits the `<Entity>Repository` contract, materializes it beside a
/// sibling entity stub in a throwaway package that resolves against the repo's
/// own `package_config.json` (so the only available libraries are
/// `zuraffa_core` and `zorphy_annotation`), and requires
/// `dart analyze --fatal-infos` to accept it with **zero** unresolved
/// identifiers. It is the #121 slice of the W0 full-slice gate: the full
/// entity+repository+usecase slice stays blocked on #122 (entity archetype) and
/// #123 (usecase base), but the import/relative-import contract this issue owns
/// is falsifiable here on its own.
void main() {
  test('the emitted repository contract resolves with zero unresolved ids', () async {
    final packageConfig = File('.dart_tool/package_config.json');
    if (!packageConfig.existsSync()) {
      markTestSkipped(
        'no .dart_tool/package_config.json — run `dart pub get` first; the '
        'gate needs the resolved zuraffa_core + zorphy_annotation',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_imports_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final repositoryPath =
        'lib/src/domain/repositories/'
        '${snakeCase('Product')}_repository.dart';
    final entityPath =
        'lib/src/domain/entities/${snakeCase('Product')}/'
        '${snakeCase('Product')}.dart';

    final operations = <FileOperation>[
      FileOperation.create(
        path: entityPath,
        // A sibling entity stub satisfying the `ZorphyEntityBase` bound the
        // kernel's `ZfaQuery<T>` carries — the shape #122's archetype emits.
        // `zorphy_annotation` 3.7.0 declares the wire encoder on the archetype
        // base, with the recursion policy a generic hop forwards, so even the
        // sibling stub has to write a real payload.
        content:
            "import 'package:zorphy_annotation/zorphy_annotation.dart';\n"
            'class Product implements ZorphyEntityBase<String> {\n'
            '  const Product({required this.id});\n'
            '\n'
            '  final String id;\n'
            '\n'
            '  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64})'
            ' =>\n'
            "      <String, Object?>{'id': id};\n"
            '}\n',
      ),
      ...await _repositoryOperations(),
    ];

    final sandbox = Directory(p.join(temp.path, 'app'))..createSync();
    for (final operation in operations) {
      final target = File(p.join(sandbox.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content ?? '');
    }
    final sandboxConfig = File(
      p.join(sandbox.path, '.dart_tool', 'package_config.json'),
    )..parent.createSync(recursive: true);
    sandboxConfig.writeAsStringSync(packageConfig.readAsStringSync());

    final emitted = File(p.join(sandbox.path, repositoryPath))
        .readAsStringSync();
    // The sibling entity stub carries the archetype wire encoder the resolved
    // annotation declares; without it the sandbox does not analyze at all and
    // this gate would be proving the stub, not the contract.
    expect(
      File(p.join(sandbox.path, entityPath)).readAsStringSync(),
      contains(
        'Map<String, Object?> toWire({int depth = 0, int maxDepth = 64})',
      ),
    );

    // The kernel + annotation imports are allocated from the references...
    expect(
      emitted,
      contains("import 'package:zuraffa_core/zuraffa_core.dart';"),
    );
    if (kernelReexportsZorphyAnnotation(zuraffaCoreVersion())) {
      // From dev.68 the kernel umbrella re-exports the zorphy surface, so the
      // direct annotation import is redundant (zuraffa_core#564).
      expect(
        emitted,
        isNot(
          contains(
            "import 'package:zorphy_annotation/zorphy_annotation.dart';",
          ),
        ),
      );
    } else {
      expect(
        emitted,
        contains("import 'package:zorphy_annotation/zorphy_annotation.dart';"),
      );
    }
    // ...the sibling entity is reached through a relative import...
    expect(emitted, contains("import '../entities/product/product.dart';"));
    // ...and Layer 3 is never a compile-time dependency of domain code.
    expect(emitted, isNot(contains('package:zuraffa/')));

    final analyze = Process.runSync(resolveDartExecutable(), [
      'analyze',
      '--fatal-infos',
      sandbox.path,
    ], workingDirectory: sandbox.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'emitted repository contract does not compile:\n'
          '${analyze.stdout}${analyze.stderr}',
    );
  });
}

/// The repository contract the plugin plans for `Product`.
Future<List<FileOperation>> _repositoryOperations() async {
  final fs = InMemoryFileSystem();
  final coreVersion = zuraffaCoreVersion();
  if (coreVersion != null) {
    fs.seed(
      'pubspec.lock',
      'packages:\n'
          '  zuraffa_core:\n'
          '    dependency: "direct main"\n'
          '    version: "$coreVersion"\n'
          'version: 1\n',
    );
  }
  final context = GenerationContext.create(fileSystem: fs);
  final plan = await RepositoryPlugin(entities: const ['Product'])
      .plan(context);
  return plan.operations;
}
