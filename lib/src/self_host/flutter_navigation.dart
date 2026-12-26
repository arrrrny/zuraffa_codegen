/// The deterministic `package:zuraffa_flutter` navigation emitter (issue #769).
library;

import 'package:code_builder/code_builder.dart';

import 'flutter_navigation_engine.dart';
import 'flutter_navigation_router.dart';
import 'flutter_navigation_shell.dart';
import 'flutter_navigation_support.dart';
import 'flutter_navigation_test_suite.dart';

/// One navigation file the emitter writes into `zuraffa_flutter`: the engine
/// library and the root test suite covering it.
final class FlutterNavigationFile {
  /// Creates a navigation file pair.
  const FlutterNavigationFile({
    required this.path,
    required this.library,
    required this.testPath,
    required this.test,
  });

  /// The engine library's package-relative path.
  final String path;

  /// The engine library.
  final Library library;

  /// The root test suite's package-relative path.
  final String testPath;

  /// The root test suite.
  final Library test;
}

/// Every navigation file the `zuraffa_flutter` emitter writes.
List<FlutterNavigationFile> flutterNavigationFiles() {
  return <FlutterNavigationFile>[
    FlutterNavigationFile(
      path: 'lib/src/navigation/zfa_navigation.dart',
      library: _navigationLibrary(),
      testPath: 'test/navigation/zfa_navigation_test.dart',
      test: navigationTestLibrary(),
    ),
  ];
}

/// The navigation engine library.
Library _navigationLibrary() => navLibrary(
  [
    Directive.import('dart:async'),
    Directive.import('package:flutter/widgets.dart'),
    Directive.import('package:zuraffa_core/zuraffa_core.dart'),
  ],
  [
    ...flutterNavigationEngineBody(),
    ...flutterNavigationRouterBody(),
    ...flutterNavigationShellBody(),
  ],
);

// ---------------------------------------------------------------------------
// Minimal code_builder helpers (the bridge emitters keep their own copies;
// these are the subset the navigation engine needs).
// ---------------------------------------------------------------------------

/// A plain reference (a local type or a `dart:core` type).
