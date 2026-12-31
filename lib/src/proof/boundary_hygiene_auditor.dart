// zci-manifest-check: ignore-file — proof auditor — names the banned symbols it detects
/// The proof.v2 trust-boundary & two-axis auditor (ZCG-013 / issue #47).
///
/// [BoundaryHygieneAuditor] is a pure function of a source tree: it parses each
/// Dart file under [root] with the analyzer AST (AGENTS.md rule 1 — never a
/// regex over source) and reports one [BoundaryViolation] per broken rule. The
/// rules are the `ZFA001`–`ZFA007` family:
///
///  * `ZFA001` — CRUD axis: `domain/repositories/` interfaces end in
///    `Repository`; concrete `*Repository` classes live in `data/datasources/`
///    and end in `DataSource`.
///  * `ZFA002` — behavioral axis: `domain/services/` interfaces end in
///    `Service`; concrete `*Service` classes live in `data/providers/` and end
///    in `Provider`.
///  * `ZFA003` — zero `*Impl` suffixes on any class, mixin, typedef or file.
///  * `ZFA004` — domain & presentation purity: no `package:flutter`, no
///    `data/datasources` / `data/providers` imports, no `.fromWire(...)` calls.
///    A Flutter plugin's `presentation/` is exempt from the flutter-import
///    half only: it is Flutter widget code by design (#756).
///  * `ZFA005` — UseCase / controller dependency inversion: only `*Repository`
///    / `*Service` interfaces, never `*DataSource` / `*Provider`.
///  * `ZFA006` — trusted boundary & context-last: `Repository`/`Service`/
///    `UseCase` methods take `ZfaContext` last and return `Result`. A
///    `*Controller` is graded only when it extends a Zuraffa base type, an
///    `@override` of a framework base member is never graded (#756), a private
///    helper is an implementation detail and never graded (#858), and a
///    `ZfaStreamUseCase`'s declared helpers are never graded either: the
///    overridden `execute` is its entry point and the stream's item type
///    carries per-item outcomes, typed failures and identity included (#858).
///    A static member is never graded (no instance boundary), and neither is a
///    getter or setter for ZFA006 (it cannot take another parameter). A
///    lifecycle `dispose()` is exempt too: it releases resources, it is no
///    request boundary, and the kernel's own disposal contracts are plain
///    `void` / `Future<void>` (#1338). On the
///    kernel's own tree a bodiless declaration on an abstract class is the
///    framework contract it defines (a port or a base template, whose `call`
///    is the boundary) and a concrete kernel service's synchronous member is
///    an accessor, so neither is graded (#1183). ZFA007 still grades a
///    setter's bool parameter (#1186).
///  * `ZFA002` — behavioral axis, with the `data/providers` placement check
///    not applied on the kernel's own tree: its effect-domain layout puts
///    concrete providers beside their ports (#1183).
///  * `ZFA008` — UI & store contract skew: a screen document's binding URIs
///    and `contractId` selectors must agree with the tree's zorphy models and
///    its codec registry (tree-scoped, [ContractSkewAudit]).
///  * `ZFA009` — deterministic durable task identity.
///  * `ZFA010` — wire/persistence types are zorphy archetypes: a concrete
///    class must not declare a `toWire()` / `fromWire()` codec in a library
///    without `part '<name>.zorphy.dart';`.
///
/// The additive hygiene family (`action_plan/41.md`) extends the same auditor
/// without renumbering anything above:
///
///  * `ZFA000` — Dart syntax / parse errors: a file that does not parse cannot
///    be proven, so every parser diagnostic is surfaced verbatim.
///  * `ZFA011` — no `dynamic` type annotations in audited project sources
///    (builder output is exempt, #1246).
///  * `ZFA012` — no legacy `fromJson` / `toJson` members, calls or named
///    constructors in audited project sources: wire data crosses boundaries
///    through strict Zorphy codecs.
///  * `ZFA013` — no `HiveCePersistenceDescriptor` references or
///    `ZfaPersistenceDescriptor.hiveCe(...)` calls (the Hive backend is
///    permanently out of scope, #79 ruling Q27).
///  * `ZFA014` — no `// ignore:` / `// ignore_for_file:` lint suppression
///    comments in audited project sources: a suppressed warning is an
///    unproven claim (builder output is exempt, #1246).
///
/// The consumer-application family (`ZFA015`–`ZFA018`, `ZFA020`) is carried by
/// `AppHygieneAuditor` (`zfa proof check --app <path>`) — it proves a consumer
/// app consumes the generated framework completely, so its rules are declared
/// here (one `BoundaryRule` enum is the single source of truth for the wire
/// codes and their `--> fix:` hints) and detected there.
///
///  * `ZFA015` — no hand-written architecture glue where a generated artifact
///    belongs (a `*Service` adapter in `data/providers/` for a port the app
///    does not declare itself is exempt: `ZFA002` mandates that home and a
///    core port has no generator, #946).
///  * `ZFA016` — no `get_it` / `provider` locator or notifier reactivity
///    outside `presentation/`.
///  * `ZFA017` — no v7 `CancelToken`, and no `package:zuraffa*` import resolved
///    from a 7.x package.
///  * `ZFA018` — no wall clock / random source inside a durable phase body.
///
/// Violations are sorted by `(path, code, message)` so the same tree always
/// yields the same report.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
import 'package:pub_semver/pub_semver.dart';

import 'federated_plugin_audit.dart';
import 'contract_skew_audit.dart';
import 'proof_diagnostic.dart';
import 'identity_determinism.dart';
import 'receipt_verifier.dart';

part 'boundary_rules.dart';
part 'boundary_audit_entry_points.dart';
part 'boundary_tree_audit.dart';
part 'boundary_class_audit.dart';
part 'boundary_visitors.dart';
part 'boundary_visitors_helpers.dart';

part 'boundary_hygiene_auditor.zorphy.dart';

/// One rule the auditor enforces.
final class BoundaryHygieneAuditor {
  /// Creates an auditor over [root].
  ///
  /// [root] is optional: an auditor built without one still answers
  /// [auditSource] / [auditUnit], the single-source seam a generator runs over
  /// its own emitted output before the file ever reaches a tree.
  const BoundaryHygieneAuditor({this.root});

  /// The source tree to audit, or `null` for a source-only auditor.
  final String? root;
}
