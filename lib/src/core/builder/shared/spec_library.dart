/// Typed `Reference` builders for the three Zuraffa v8 layers.
///
/// Every generated symbol the kernel emits is referenced through one of these
/// helpers, so the package URI a symbol comes from is declared in exactly one
/// place. Layer 1 is `zuraffa_core` + the zorphy annotations; Layer 3 is
/// `zuraffa` / `zuraffa_flutter`. The generator (Layer 2) never names a Layer 3
/// import in its own `lib/`, it only builds references that emitted code carries.
library;

import 'package:code_builder/code_builder.dart';

/// The canonical `package:` URIs the generator references.
abstract final class SpecUrls {
  /// Layer 1 — the kernel descriptors and runtime.
  static const String zuraffaCore = 'package:zuraffa_core/zuraffa_core.dart';

  /// Layer 1 — the kernel's testing surface: test doubles, proofs and the
  /// conformance suites (`MockScenarioPolicy`, `VirtualClock`, …).
  static const String zuraffaCoreTesting = 'package:zuraffa_core/testing.dart';

  /// The zorphy v3 annotations (`@ZorphyEntity`, `ZorphyField<T, V>`, …).
  static const String zorphyAnnotation =
      'package:zorphy_annotation/zorphy_annotation.dart';

  /// The GraphQL protocol driver the generated operations and datasources
  /// target (`GraphqlOperation`, `GraphqlPort`).
  static const String zuraffaGraphql =
      'package:zuraffa_graphql/zuraffa_graphql.dart';

  /// Layer 3 — the generated application package.
  static const String zuraffa = 'package:zuraffa/zuraffa.dart';

  /// Layer 3 — the generated Flutter package.
  static const String zuraffaFlutter =
      'package:zuraffa_flutter/zuraffa_flutter.dart';

  /// The TUI runtime the generated screen binds to (`zuraffa_tui`).
  static const String zuraffaTui = 'package:zuraffa_tui/zuraffa_tui.dart';

  /// The navigation runtime the generated router is built on.
  static const String goRouter = 'package:go_router/go_router.dart';

  /// The Flutter widgets library the generated router names for
  /// `NavigatorObserver`, `GlobalKey<NavigatorState>` and `NavigatorState`.
  static const String flutterWidgets = 'package:flutter/widgets.dart';
}

/// Centralized, typed [Reference] builders.
abstract final class SpecLibrary {
  /// A symbol from Layer 1 (`package:zuraffa_core/zuraffa_core.dart`).
  static Reference zuraffaCore(String symbol) =>
      refer(symbol, SpecUrls.zuraffaCore);

  /// A symbol from the kernel's testing surface
  /// (`package:zuraffa_core/testing.dart`).
  static Reference zuraffaCoreTesting(String symbol) =>
      refer(symbol, SpecUrls.zuraffaCoreTesting);

  /// A symbol from the zorphy annotations library.
  static Reference zorphyAnnotation(String symbol) =>
      refer(symbol, SpecUrls.zorphyAnnotation);

  /// A symbol from Layer 3 (`package:zuraffa/zuraffa.dart`).
  static Reference zuraffa(String symbol) => refer(symbol, SpecUrls.zuraffa);

  /// A symbol from Layer 3 (`package:zuraffa_flutter/zuraffa_flutter.dart`).
  static Reference zuraffaFlutter(String symbol) =>
      refer(symbol, SpecUrls.zuraffaFlutter);

  /// The `ZorphyField<T, V>` descriptor reference.
  static Reference zorphyField() => zorphyAnnotation('ZorphyField');
}
