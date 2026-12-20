/// Which `zuraffa_core` barrel a generated file must import for the kernel
/// surface it names.
///
/// The kernel is split into two public barrels, and the split moved in
/// `8.0.0-dev.34` (kernel #294/#302):
///
/// * `package:zuraffa_core/zuraffa_core.dart` — the umbrella (`runtime.dart` +
///   `durable.dart`), i.e. the production surface;
/// * `package:zuraffa_core/testing.dart` — the test-only proof machinery.
///
/// Through `dev.33` the proof types (`ZfaVirtualClock`, `ZfaProofHarness`,
/// `ZfaProofSuite`, `ZfaBoundaryFuzzRunner`, `ZfaWireBoundaryProof`,
/// `ZfaWorldDifferentialGate`) were exported from the runtime barrel too. From
/// `dev.34` they live in `testing.dart` only, because they are test-only and
/// must not sit in a runtime import graph.
///
/// A generated file that names one of them must therefore import `testing.dart`
/// whenever it targets `dev.34`+, or it fails `dart analyze --fatal-infos` with
/// `undefined_class` / `undefined_function`. It must **not** import it below
/// `dev.34`: the symbol is already visible from the runtime barrel there, so
/// the import is unused and `unused_import` is an error in this repo.
///
/// This is the single source of truth for that decision — every emitter that
/// can name a proof type routes through [kernelBarrelsFor].
library;

import 'package:pub_semver/pub_semver.dart';

/// The production barrel of the kernel (umbrella over runtime + durable).
const String kernelRuntimeBarrelUrl = 'package:zuraffa_core/zuraffa_core.dart';

/// The test-only proof barrel of the kernel.
const String kernelTestingBarrelUrl = 'package:zuraffa_core/testing.dart';

/// The aggregate Layer 3 facade barrel.
const String zuraffaBarrelUrl = 'package:zuraffa/zuraffa.dart';

/// The Flutter facade barrel, which re-exports [zuraffaBarrelUrl].
///
/// A consumer app that declares `zuraffa_flutter` already depends on this
/// package, so generated app files import it instead of the aggregate
/// `zuraffa` package the ecosystem manifest check bans from production
/// dependencies (zuraffa_codegen#1236).
const String zuraffaFlutterBarrelUrl =
    'package:zuraffa_flutter/zuraffa_flutter.dart';

/// The kernel barrel a generated app file imports for the packages the
/// consumer declares: the Flutter facade when it declares `zuraffa_flutter`,
/// the aggregate facade otherwise.
///
/// The aggregate `zuraffa` package is a manifest-check violation as a
/// production dependency, but a pure-Dart app has no Flutter facade to import
/// from, so the direct barrel stays its only option.
String kernelBarrelFor(Set<String> declaredDependencies) =>
    declaredDependencies.contains('zuraffa_flutter')
    ? zuraffaFlutterBarrelUrl
    : zuraffaBarrelUrl;

/// The first kernel release that keeps the proof machinery in
/// [kernelTestingBarrelUrl] only (kernel #294/#302).
final Version proofMachineryMovedToTesting = Version(8, 0, 0, pre: 'dev.34');

/// Whether [coreVersion] targets a kernel that keeps the proof machinery in the
/// testing barrel.
///
/// An unparsable version answers `false`: that reproduces the shape emitted
/// before the split, so an unknown target degrades to the behaviour that was
/// already shipping rather than guessing a new surface.
bool proofMachineryLivesInTesting(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= proofMachineryMovedToTesting;
}

/// The first kernel release that ships the module lifecycle contract itself
/// (`ZfaModule` / `ZfaBootstrapBuilder`, zuraffa_core#291).
///
/// A generated bootstrap declares that contract for a kernel that does not ship
/// it. From this release on the kernel owns it, so a generated library that
/// declared a second `ZfaModule` would make every consumer that imports both
/// the generated bootstrap and `zuraffa_core/durable.dart` fail to compile with
/// `'ZfaModule' is imported from both ...` — one type, one declaration.
final Version kernelModuleContract = Version(8, 0, 0, pre: 'dev.34');

/// The last kernel release that predates the OS-tier background scheduler
/// port (`ZfaBackgroundSchedulerPort`, zuraffa_core#412).
///
/// The port merged into the kernel's master after this release, and every
/// later release is cut from that master, so the gate compares against the
/// last release WITHOUT it instead of guessing the next release's number.
final Version kernelBackgroundSchedulerAbsentThrough = Version(
  8,
  0,
  0,
  pre: 'dev.51',
);

/// Whether [coreVersion]'s kernel declares `ZfaBackgroundSchedulerPort`.
///
/// An unparsable version answers `false`, the same degradation
/// [kernelShipsModuleContract] makes: an unknown target keeps the shape that
/// already shipped instead of naming a type the kernel may not declare.
bool kernelShipsBackgroundSchedulerPort(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed > kernelBackgroundSchedulerAbsentThrough;
}

/// Whether [coreVersion]'s kernel declares the module lifecycle contract.
///
/// An unparsable version answers `false`, the same degradation
/// [proofMachineryLivesInTesting] makes: an unknown target keeps the shape that
/// already shipped (the bootstrap declares the contract) instead of guessing a
/// kernel that has it.
bool kernelShipsModuleContract(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= kernelModuleContract;
}

/// The barrels a generated file targeting [coreVersion] imports when it names
/// [referencesProofMachinery] symbols, in the order an import sorter expects.
///
/// [referencesRuntimeTypes] keeps the runtime barrel even for a proof file: the
/// proof harness names proof types alone, while `refresh_cycle_proof` and
/// `world_differential_gate` straddle the split (`ZfaVirtualClock` /
/// `ZfaDiffOutcome` from the testing barrel, `ZfaClock` / `ZfaMisuseError` /
/// `ZfaOutboxStorage` / `ZfaTaskStorage` from the runtime one).
List<String> kernelBarrelsFor({
  required String coreVersion,
  required bool referencesProofMachinery,
  bool referencesRuntimeTypes = true,
}) {
  if (!referencesProofMachinery || !proofMachineryLivesInTesting(coreVersion)) {
    return const <String>[kernelRuntimeBarrelUrl];
  }
  return <String>[
    kernelTestingBarrelUrl,
    if (referencesRuntimeTypes) kernelRuntimeBarrelUrl,
  ];
}
