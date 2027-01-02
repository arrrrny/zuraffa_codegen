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
/// must not sit in a runtime import graph. `ZfaVirtualClock` returned to the
/// runtime barrel in `dev.53` (kernel #421); the other proof types did not.
///
/// A generated file that names one of them must therefore import `testing.dart`
/// whenever its symbols are absent from the targeted runtime barrel, or it fails
/// `dart analyze --fatal-infos` with `undefined_class` / `undefined_function`.
/// Importing a barrel that supplies no additional used symbol is also fatal as
/// `unnecessary_import`, so clock-only and proof-specific files make distinct
/// choices.
///
/// This is the single source of truth for that decision — every emitter that
/// can name a proof type routes through [kernelBarrelsFor].
library;

import 'package:pub_semver/pub_semver.dart';

import 'spec_library.dart';

/// The production barrel of the kernel (umbrella over runtime + durable).
const String kernelRuntimeBarrelUrl = 'package:zuraffa_core/zuraffa_core.dart';

/// The test-only proof barrel of the kernel.
const String kernelTestingBarrelUrl = 'package:zuraffa_core/testing.dart';

/// The aggregate Layer 3 facade barrel.
const String zuraffaBarrelUrl = SpecUrls.zuraffa;

/// The Flutter facade barrel, which re-exports [zuraffaBarrelUrl] plus the
/// Flutter bridges.
///
/// Only Flutter-bound emitters and bridges import it. A kernel file never
/// does: it is pure Dart by contract (it must run headlessly, with no Flutter
/// SDK on `PATH`), and this barrel drags the Flutter binding into its import
/// closure (zuraffa_codegen#1341).
const String zuraffaFlutterBarrelUrl = SpecUrls.zuraffaFlutter;

/// The barrel every generated kernel file imports: the aggregate facade.
///
/// The kernel emitters use only symbols [zuraffaBarrelUrl] exports, and
/// [zuraffaFlutterBarrelUrl] merely re-exports them, so declaring
/// `zuraffa_flutter` in the consumer's dependencies never changes this choice
/// (zuraffa_codegen#1341). Whether the composed pubspec appends its own
/// `zuraffa:` line is a separate decision, owned by
/// `declaredDependencies` in `pubspec_merge.dart`.
const String kernelBarrelUrl = zuraffaBarrelUrl;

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

/// The last kernel release that predates the module-contributed task
/// registrars and background schedules (`ZfaBootstrapBuilder.taskRegistrars` /
/// `.backgroundSchedules`, zuraffa_core#496).
///
/// The contributions merged into the kernel's master after this release, and
/// every later release is cut from that master, so the gate compares against
/// the last release WITHOUT them instead of guessing the next release's
/// number.
final Version kernelModuleRegistrationsAbsentThrough = Version(
  8,
  0,
  0,
  pre: 'dev.60',
);

/// Whether [coreVersion]'s kernel declares the module-contributed task
/// registrars and background schedules.
///
/// An unparsable version answers `false`, the same degradation
/// [kernelShipsBackgroundSchedulerPort] makes: an unknown target keeps the
/// shape that already shipped instead of naming a member the kernel may not
/// declare.
bool kernelShipsModuleRegistrations(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed > kernelModuleRegistrationsAbsentThrough;
}

/// The last kernel release that predates the coordinated drain
/// (`ZfaTaskRunner.drainAndClose` / `ZfaSupervisor.drainAndClose` /
/// `ZfaReactionBus.drainAndClose`, zuraffa_core#345).
///
/// The drain merged into the kernel's master after this release, and every
/// later release is cut from that master, so the gate compares against the
/// last release WITHOUT it instead of guessing the next release's number.
final Version kernelDrainAndCloseAbsentThrough = Version(
  8,
  0,
  0,
  pre: 'dev.40',
);

/// Whether [coreVersion]'s kernel declares the coordinated drain.
///
/// An unparsable version answers `false`, the same degradation
/// [kernelShipsModuleRegistrations] makes: an unknown target keeps the shape
/// that already shipped instead of naming a member the kernel may not declare.
bool kernelShipsDrainAndClose(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed > kernelDrainAndCloseAbsentThrough;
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

/// Which kernel proof surface a generated file names.
enum KernelProofReference {
  /// No proof symbol; only the runtime barrel is needed.
  none,

  /// `ZfaVirtualClock`, which returned to the runtime barrel in dev.53.
  virtualClock,

  /// Proof types that remain in the testing barrel after the dev.53 re-export.
  testingMachinery,
}

/// The first kernel release that re-exports `ZfaVirtualClock` from runtime
/// (kernel #421).
final Version virtualClockReturnedToRuntime = Version(8, 0, 0, pre: 'dev.53');

/// Whether [coreVersion]'s runtime barrel exports `ZfaVirtualClock`.
///
/// An unparsable version answers `true`, preserving the pre-split shape rather
/// than guessing a testing-only surface.
bool virtualClockLivesInRuntime(String coreVersion) {
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return true;
  }
  return parsed < proofMachineryMovedToTesting ||
      parsed >= virtualClockReturnedToRuntime;
}

/// The first kernel release that re-exports the `zorphy_annotation` surface
/// from its umbrella barrel (zuraffa_core#564).
///
/// Through this release the aggregate facade (`package:zuraffa_core/zuraffa_core.dart`)
/// re-exports the zorphy annotations, so a generated file that names an
/// annotation needs no explicit `package:zorphy_annotation/...` import — the
/// redundant import PR #1915 removes for controller/state presentation files
/// applies to every emitter that threads the consumer's locked core version.
final Version kernelReexportsZorphyAnnotationFrom = Version(
  8,
  0,
  0,
  pre: 'dev.68',
);

/// The first kernel release whose umbrella hides `zorphy_annotation.Field`
/// from the surface it re-exports (zuraffa_core#2618), and the release that
/// ends the hide ([kernelZorphyFieldHiddenUntil]).
///
/// The hide ran dev.72–dev.75, where the descriptor parts named the bare
/// generic descriptor (an entity-typed one), and a generated root that
/// imported only the
/// umbrella could not compile. From 8.0.0-dev.76 the bare class no longer
/// exists — zorphy 5.0.0 renamed it `ZorphyDescriptorField` (issues
/// #1746/#1747) — so the umbrella hides nothing again and re-exports the
/// renamed descriptor unqualified; the direct `package:zorphy_annotation/...`
/// import the hide drove would then be redundant and fatal under
/// `--fatal-infos` (`unnecessary_import`).
final Version kernelZorphyFieldHiddenFrom = Version(8, 0, 0, pre: 'dev.72');

/// The first kernel release with nothing left to hide — the bare `Field` the
/// dev.72–dev.75 hide withheld no longer exists (zorphy 5.0.0 renamed it
/// `ZorphyDescriptorField`, #2682), and the umbrella re-exports the renamed
/// descriptor unqualified.
final Version kernelZorphyFieldHiddenUntil = Version(8, 0, 0, pre: 'dev.76');

/// Whether [coreVersion]'s kernel re-exports the `zorphy_annotation` surface
/// from its umbrella barrel, making an explicit annotation import redundant.
///
/// An absent (`null`) or unparsable target answers `false`: the import stays,
/// which is the shape that compiled before the reexport and cannot lose a
/// symbol. That is the same degradation [proofMachineryLivesInTesting] makes.
///
/// From dev.72 the re-export withholds `Field`
/// ([kernelZorphyAnnotationHidesField]); a root whose generated `.zorphy.dart`
/// part names `Field` must still import the annotation package directly.
bool kernelReexportsZorphyAnnotation(String? coreVersion) {
  if (coreVersion == null) return false;
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= kernelReexportsZorphyAnnotationFrom;
}

/// Whether [coreVersion]'s umbrella hides `zorphy_annotation.Field`
/// (zuraffa_core#2618).
///
/// True only through the dev.72–dev.75 hide era, where the umbrella withheld
/// bare `Field`, which the descriptor parts named, so a generated root had to
/// import the annotation package directly. From dev.76 the bare class no
/// longer exists (zorphy 5.0.0 renamed it `ZorphyDescriptorField`,
/// issues #1746/#1747) and the umbrella re-exports the renamed descriptor
/// unqualified, so the gate answers `false` and the root resolves the
/// annotation surface through [zorphyAnnotationSurfaceUri] again — the direct
/// import would be `unnecessary_import` and fatal under `--fatal-infos`.
///
/// An absent (`null`) or unparsable target answers `false`, the same
/// degradation [kernelReexportsZorphyAnnotation] makes: the umbrella import
/// keeps the shape that compiled before the hide.
bool kernelZorphyAnnotationHidesField(String? coreVersion) {
  if (coreVersion == null) return false;
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= kernelZorphyFieldHiddenFrom &&
      parsed < kernelZorphyFieldHiddenUntil;
}

/// The first kernel release that ships the Layer-3 file_wal entity-persistence
/// classes — the rows seam, the shared store adapter and the file_wal adapter —
/// on its umbrella barrel (zuraffa_core#604).
///
/// From this release the kernel exports `FileWalRows`, `FileWalStoreDataSource`,
/// `PersistentStoreDataSource`, `PersistentStoreRows` and `WalCorruption`, so an
/// emitted facade that also carries those types must hide the kernel's copies
/// on its umbrella import or every use is an `ambiguous_import`.
final Version kernelShipsFileWalPersistenceFrom = Version(
  8,
  0,
  0,
  pre: 'dev.72',
);

/// Whether [coreVersion]'s kernel exports the file_wal entity-persistence
/// classes from its umbrella barrel.
///
/// An absent (`null`) or unparsable target answers `false`, the same
/// degradation [kernelReexportsZorphyAnnotation] makes: the emitter keeps the
/// pre-dev.72 shape that compiled before the kernel exported them.
bool kernelShipsFileWalPersistence(String? coreVersion) {
  if (coreVersion == null) return false;
  final Version parsed;
  try {
    parsed = Version.parse(coreVersion.trim());
  } on FormatException {
    return false;
  }
  return parsed >= kernelShipsFileWalPersistenceFrom;
}

/// The URI the `zorphy_annotation` symbols are imported from and referenced by
/// for [coreVersion]: the umbrella barrel once it re-exports the zorphy surface
/// (dev.68+, zuraffa_core#564), else the annotation package itself. A root with
/// a zorphy-generated part that names `Field` must use the annotation package
/// directly from dev.72 ([kernelZorphyAnnotationHidesField]).
///
/// Emitters resolve every annotation reference and its import through this so
/// the redundant `package:zorphy_annotation/...` import cannot come back via
/// `CodeBuilderFactory`'s allocator — which re-emits a reference's own URI.
String zorphyAnnotationSurfaceUri(String? coreVersion) =>
    kernelReexportsZorphyAnnotation(coreVersion)
    ? SpecUrls.zuraffaCore
    : SpecUrls.zorphyAnnotation;

/// The URI a generated root carrying a zorphy-generated `.zorphy.dart` part
/// imports for the annotation surface.
///
/// The part's descriptor names `ZorphyDescriptorField<Entity, Object?>` —
/// bare `Field` before zorphy 5.0.0, the renamed class after (issues
/// #1746/#1747). In the dev.72–dev.75 hide era the umbrella withheld
/// `zorphy_annotation.Field` ([kernelZorphyAnnotationHidesField],
/// zuraffa_core#2618), so the root imports the annotation package directly.
/// From dev.76 the renamed descriptor ships on the umbrella unqualified and
/// the root follows [zorphyAnnotationSurfaceUri]: the umbrella barrel
/// (dev.68+), else the annotation package.
String zorphyRootAnnotationUri(String? coreVersion) =>
    kernelZorphyAnnotationHidesField(coreVersion)
    ? SpecUrls.zorphyAnnotation
    : zorphyAnnotationSurfaceUri(coreVersion);

/// The barrels a generated file targeting [coreVersion] imports for [proofReference],
/// in the order an import sorter expects.
///
/// [referencesRuntimeTypes] keeps the runtime barrel alongside testing-only
/// proof types. A clock-only file needs just one barrel on every kernel: the
/// runtime barrel outside dev.34–dev.52 and both barrels in that interval when
/// it also names runtime types.
List<String> kernelBarrelsFor({
  required String coreVersion,
  required KernelProofReference proofReference,
  bool referencesRuntimeTypes = true,
}) {
  final testingRequired = switch (proofReference) {
    KernelProofReference.none => false,
    KernelProofReference.virtualClock => !virtualClockLivesInRuntime(
      coreVersion,
    ),
    KernelProofReference.testingMachinery => proofMachineryLivesInTesting(
      coreVersion,
    ),
  };
  if (!testingRequired) return const <String>[kernelRuntimeBarrelUrl];
  return <String>[
    kernelTestingBarrelUrl,
    if (referencesRuntimeTypes) kernelRuntimeBarrelUrl,
  ];
}
