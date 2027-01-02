import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_runner.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// **W0 — the structural half of the v8 promise, now executable.**
///
/// Every other test in this package matches emitted strings or AST shapes in
/// isolation. None of them sees the SHAPE OF THE WHOLE SLICE: which files a
/// chain emits, whether the emitted archetype keeps its `$` prefix and its
/// `part`/import directives (zuraffa_codegen#121/#122), or whether a paired test
/// ships with the artifact. A bare exit-code assertion passes even when the
/// emitted structure drops any of that.
///
/// This test plans an entity+repository slice and pins, from the plan itself:
///  - the EXACT generated file list (no extra, no missing artifact);
///  - key AST/symbol presence in the emitted sources — the `$Product`
///    archetype, its `part`/import directives, and `ProductRepository`
///    importing `zuraffa_core` and the emitted entity;
///  - that every emitted file parses as syntactically valid Dart.
///
/// Documented exclusions, verified rather than assumed:
///  * The usecase step is not in the single-run slice. The generator resolves
///    a usecase's referenced types against the consumer's on-disk `lib/`, not
///    against the same run's planned outputs, so a single-run three-step slice
///    (`entity`+`repository`+`usecase`) throws `ZfaMisuseError` ("... declared
///    by no library") in any bare root — measured, not assumed. That is a
///    generator characteristic (lib behaviour), not this test's to fix here.
///  * The entity's `part 'product.zorphy.dart'` is a build_runner output, not a
///    make plan operation, so it is not in the plan's file list (the check
///    sandbox generates it via build_runner, which is why `--check` is green).
///  * The semantic `dart analyze --fatal-infos` gate is not re-run here: a
///    `--check` of this slice measured ~340s cold (sandbox analyze over the
///    project graph), over a sane default-lane timeout and over the original
///    2-minute timeout that kept this file skipped. Compilation of emitted
///    slices is gated by the repo's dedicated compiles_clean suite
///    (test/plugins/compiles_clean_test.dart, ecosystem_compiles_clean_test.dart),
///    unchanged by this chore. This test pins structure fast and green.
///
/// RED-first (issue #2318): removing an emitted class declaration from the
/// emitted output fails the symbol assertions below; restoring it goes green.
/// See the PR body for the measured RED/GREEN run.
void main() {
  test('the emitted entity+repository slice pins its exact file list and key '
      'symbols/directives (not a bare exit code)', () async {
    final outcome = await runMake(
      steps: [
        parseStepToken('entity:Product'),
        parseStepToken('repository:Product'),
      ],
      root: Directory.current.path,
      dryRun: true,
    );

    expect(
      outcome.exitCode,
      0,
      reason:
          'the slice must plan green:\n${outcome.lines.join('\n')}'
          '${outcome.diagnostics.join('\n')}',
    );
    expect(outcome.operations, isNotEmpty);

    // EXACT generated file list — no extra, no missing artifact.
    final emitted = outcome.operations.map((op) => op.path).toList()..sort();
    expect(emitted, [
      'lib/src/domain/entities/product/product.dart',
      'lib/src/domain/repositories/product_repository.dart',
      'test/domain/entities/product/product_test.dart',
    ], reason: 'the slice must emit exactly this file list, got: $emitted');

    final byPath = {
      for (final op in outcome.operations) op.path: op.content ?? '',
    };
    final entity = byPath['lib/src/domain/entities/product/product.dart']!;
    final repository =
        byPath['lib/src/domain/repositories/product_repository.dart']!;

    // Key AST/symbol presence in the emitted sources.
    expect(
      _declaresClass(entity, r'$Product'),
      isTrue,
      reason:
          'the entity must declare the Product archetype with a '
          'leading dollar sign (#122)',
    );
    expect(
      _hasPartDirective(entity),
      isTrue,
      reason: 'the emitted entity must carry its part directive (#121)',
    );
    // #121 originally pinned a direct `package:zorphy_annotation/...` import on
    // the entity root. On the default dev.75 kernel the zuraffa_core umbrella
    // wholesale re-exports zorphy_annotation (incl. Field, zuraffa_core#2654),
    // so the umbrella import is the correct one and the redundant direct import
    // is correctly omitted — and `dart analyze --fatal-infos` would flag a
    // redundant direct import as unnecessary_import (the vendure clean gate).
    // The direct import is required only on kernels whose umbrella hides
    // `Field` (dev.72–74, and dev.76+ when the zorphy 5.x line resumes the
    // hide); that decision is pinned in kernel_barrels_test and the clean gates.
    expect(
      _importsPackage(entity, 'package:zuraffa_core'),
      isTrue,
      reason:
          'the entity must import the zuraffa_core umbrella, which '
          're-exports zorphy_annotation on dev.75 (#121)',
    );
    expect(
      _declaresClass(repository, 'ProductRepository'),
      isTrue,
      reason: 'the repository must declare ProductRepository',
    );
    expect(
      _importsPackage(repository, 'package:zuraffa_core'),
      isTrue,
      reason: 'the repository must import zuraffa_core (#121)',
    );
    expect(
      _importsPackage(repository, 'entities/product/product.dart'),
      isTrue,
      reason: 'the repository must reference the emitted entity',
    );

    // Every emitted file parses without syntax errors (cheap,
    // compile-adjacent; the semantic analyze gate is the compiles_clean suite).
    for (final entry in byPath.entries) {
      expect(
        parseString(content: entry.value).errors,
        isEmpty,
        reason: '${entry.key} must parse without syntax errors',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}

/// Whether [source] declares a class named [name] (AST, syntax parse only).
bool _declaresClass(String source, String name) {
  for (final declaration in parseString(content: source).unit.declarations) {
    if (declaration is ClassDeclaration &&
        declaration.namePart.typeName.toString() == name) {
      return true;
    }
  }
  return false;
}

/// Whether [source] carries a `part` directive (AST).
bool _hasPartDirective(String source) {
  for (final directive in parseString(content: source).unit.directives) {
    if (directive is PartDirective) return true;
  }
  return false;
}

/// Whether [source] imports a package/path whose URI contains [substring] (AST).
bool _importsPackage(String source, String substring) {
  for (final directive in parseString(content: source).unit.directives) {
    if (directive is ImportDirective) {
      final value = directive.uri.stringValue;
      if (value != null && value.contains(substring)) return true;
    }
  }
  return false;
}
