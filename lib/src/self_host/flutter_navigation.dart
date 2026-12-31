/// The deterministic `package:zuraffa_flutter` navigation emitter (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';

import 'flutter_navigation_engine.dart';
import 'flutter_navigation_router.dart';
import 'flutter_navigation_shell.dart';
import 'flutter_navigation_support.dart';
import 'flutter_navigation_test_suite.dart';

/// One part file of the split navigation facade (issue #1865).
final class FlutterNavigationPart {
  /// Creates a navigation part.
  const FlutterNavigationPart({required this.path, required this.body});

  /// The part's package-relative path, e.g.
  /// `lib/src/navigation/zfa_navigation_engine.dart`.
  final String path;

  /// The part's declarations.
  final List<Spec> body;
}

/// The split `zfa_navigation.dart` facade (issue #1865): a parent carrying the
/// imports and one part directive per sibling, plus the part files themselves.
/// Every emitted file is <=600 LOC; the public API is the single library the
/// split replaces, byte-identical when the parts are reassembled.
final class FlutterNavigationSplit {
  /// Creates a navigation split.
  const FlutterNavigationSplit({
    required this.parentPath,
    required this.imports,
    required this.parts,
  });

  /// The parent's package-relative path.
  final String parentPath;

  /// The imports the parent carries, and so every part (parts share the
  /// parent's library scope and import scope).
  final List<Directive> imports;

  /// The sibling part files, in emission order.
  final List<FlutterNavigationPart> parts;

  /// The parent library: the imports and one part directive per part, with no
  /// declarations of its own.
  Library get parent => Library((lib) {
    lib.directives.addAll(imports);
    lib.directives.addAll([
      for (final part in parts) Directive.part(_partUri(part.path)),
    ]);
  });

  /// A part library: the part's declarations only. Parts cannot carry imports
  /// and inherit the parent's, so a part is a bare body.
  Library partLibrary(FlutterNavigationPart part) =>
      Library((lib) => lib.body.addAll(part.body));

  /// The part's file name relative to the parent (both live in one directory).
  static String _partUri(String partPath) => partPath.split('/').last;
}

/// One navigation file the emitter writes into `zuraffa_flutter`: the split
/// engine facade and the root test suite covering it (issue #1865).
final class FlutterNavigationFile {
  /// Creates a navigation file pair.
  const FlutterNavigationFile({
    required this.path,
    required this.split,
    required this.testPath,
    required this.test,
  });

  /// The parent facade's package-relative path.
  final String path;

  /// The split facade: the parent plus its part siblings.
  final FlutterNavigationSplit split;

  /// The root test suite's package-relative path.
  final String testPath;

  /// The root test suite.
  final Library test;
}

/// Every navigation file the `zuraffa_flutter` emitter writes.
List<FlutterNavigationFile> flutterNavigationFiles() {
  final imports = <Directive>[
    Directive.import('dart:async'),
    Directive.import('package:flutter/widgets.dart'),
    // The router defers an in-build-phase page removal out of the build
    // phase (issue #2541, defect B); parts share the parent's imports.
    Directive.import(
      'package:flutter/scheduler.dart',
      show: ['SchedulerBinding', 'SchedulerPhase'],
    ),
    Directive.import('package:zuraffa_core/zuraffa_core.dart'),
  ];
  const parentPath = 'lib/src/navigation/zfa_navigation.dart';
  // The router body is the largest single block (871 lines) and would breach
  // the 600-LOC per-file ceiling alone, so it is partitioned greedily between
  // Specs at a 590-line budget (the real files add a `part of` edge; 590 keeps
  // them under 600). A partition cuts between Specs, never within one, and all
  // parts share the parent's library scope, so the public API is untouched.
  final routerChunks = _splitRouterBody();
  return <FlutterNavigationFile>[
    FlutterNavigationFile(
      path: parentPath,
      split: FlutterNavigationSplit(
        parentPath: parentPath,
        imports: imports,
        parts: <FlutterNavigationPart>[
          FlutterNavigationPart(
            path: 'lib/src/navigation/zfa_navigation_engine.dart',
            body: flutterNavigationEngineBody(),
          ),
          for (var i = 0; i < routerChunks.length; i++)
            FlutterNavigationPart(
              path:
                  'lib/src/navigation/'
                  'zfa_navigation_router${_ordinalSuffix(i + 1)}.dart',
              body: routerChunks[i],
            ),
          FlutterNavigationPart(
            path: 'lib/src/navigation/zfa_navigation_shell.dart',
            body: flutterNavigationShellBody(),
          ),
        ],
      ),
      testPath: 'test/navigation/zfa_navigation_test.dart',
      test: navigationTestLibrary(),
    ),
  ];
}

/// The router body partitioned into line-budgeted chunks (issue #1865).
///
/// Deterministic and computed once: the router body is fixed, and cutting
/// between Specs at a 590-line budget keeps every emitted file under the 600-LOC
/// ceiling with room for the `part of` edge.
List<List<Spec>> _splitRouterBody() =>
    _routerChunks ??= _partitionByLines(flutterNavigationRouterBody(), 590);

List<List<Spec>>? _routerChunks;

/// Partitions [body] into contiguous chunks each emitting to at most
/// [budgetLines] lines, cutting only between Specs. A single Spec larger than
/// the budget becomes its own chunk (it cannot be split without breaking a
/// declaration, which the corpus does not contain).
List<List<Spec>> _partitionByLines(List<Spec> body, int budgetLines) {
  int linesOf(List<Spec> specs) =>
      CodeBuilderFactory.emit(Library((lib) => lib.body.addAll(specs)))
          .split('\n')
          .length;
  final chunks = <List<Spec>>[];
  var chunk = <Spec>[];
  for (final spec in body) {
    if (chunk.isNotEmpty && linesOf([...chunk, spec]) > budgetLines) {
      chunks.add(chunk);
      chunk = <Spec>[spec];
    } else {
      chunk = [...chunk, spec];
    }
  }
  if (chunk.isNotEmpty) chunks.add(chunk);
  return chunks;
}

/// The file-name suffix for the 1-based router chunk: `` (1), `_two` (2), ...
String _ordinalSuffix(int n) => switch (n) {
  1 => '',
  2 => '_two',
  3 => '_three',
  _ => '_n$n',
};

/// The single library the split replaces: the parent imports and every part's
/// declarations reassembled. Emitting it must equal the pre-split facade, which
/// is the API-identity and losslessness proof.
Library flutterNavigationSingleLibrary() =>
    navLibrary(flutterNavigationFiles().single.split.imports, [
      for (final part in flutterNavigationFiles().single.split.parts)
        ...part.body,
    ]);

// ---------------------------------------------------------------------------
// Minimal code_builder helpers (the bridge emitters keep their own copies;
// these are the subset the navigation engine needs).
// ---------------------------------------------------------------------------

/// A plain reference (a local type or a `dart:core` type).
