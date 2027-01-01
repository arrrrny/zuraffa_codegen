import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';

/// Pins where the kernel's proof machinery lives, because the answer decides
/// which barrel a generated file imports and both wrong answers are fatal:
/// importing the runtime barrel on `dev.34`+ leaves the symbol undefined, and
/// importing the testing barrel below `dev.34` makes the import unused.
///
/// The split is kernel #294/#302: through `dev.33` the proof types were
/// exported from the runtime barrels; from `dev.34` they live in
/// `package:zuraffa_core/testing.dart`. Kernel #421 returned only
/// `ZfaVirtualClock` to the runtime barrel in `dev.53`.
void main() {
  group('proofMachineryLivesInTesting', () {
    test('is false for the kernels that still export it from runtime', () {
      for (final version in <String>['8.0.0-dev.1', '8.0.0-dev.33']) {
        expect(
          proofMachineryLivesInTesting(version),
          isFalse,
          reason: '$version still exports the proof types from runtime.dart',
        );
      }
    });

    test('is true from dev.34 on', () {
      expect(proofMachineryLivesInTesting('8.0.0-dev.34'), isTrue);
      expect(proofMachineryLivesInTesting('8.0.0-dev.35'), isTrue);
      expect(proofMachineryLivesInTesting('8.0.0'), isTrue);
    });

    test('compares prerelease numbers numerically, not lexically', () {
      // `dev.9` sorts before `dev.34` only if the identifiers are compared as
      // numbers; a string compare would put `dev.9` after `dev.34` and flip
      // the decision for an older kernel.
      expect(proofMachineryLivesInTesting('8.0.0-dev.9'), isFalse);
      expect(proofMachineryLivesInTesting('8.0.0-dev.34'), isTrue);
    });

    test('an unparsable target keeps the pre-split shape', () {
      // Degrading to the surface that was already shipping beats guessing a
      // new one: a bad stamp must not silently emit an import the kernel may
      // not have.
      expect(proofMachineryLivesInTesting(''), isFalse);
      expect(proofMachineryLivesInTesting('not-a-version'), isFalse);
    });
  });

  group('kernelShipsBackgroundSchedulerPort', () {
    test('is false through the last release without the port', () {
      for (final version in <String>['8.0.0-dev.1', '8.0.0-dev.51']) {
        expect(
          kernelShipsBackgroundSchedulerPort(version),
          isFalse,
          reason: '$version predates zuraffa_core#412',
        );
      }
    });

    test('is true for every release cut after it', () {
      // The port merged into master after dev.51, so ANY later version carries
      // it: the gate compares against the last release without it instead of
      // guessing the next release number.
      expect(kernelShipsBackgroundSchedulerPort('8.0.0-dev.52'), isTrue);
      expect(kernelShipsBackgroundSchedulerPort('8.0.0-dev.100'), isTrue);
      expect(kernelShipsBackgroundSchedulerPort('8.0.0'), isTrue);
    });

    test('an unparsable target keeps the shipped shape', () {
      expect(kernelShipsBackgroundSchedulerPort(''), isFalse);
      expect(kernelShipsBackgroundSchedulerPort('not-a-version'), isFalse);
    });
  });

  group('kernelShipsModuleRegistrations', () {
    test('is false through the last release without them', () {
      for (final version in <String>[
        '8.0.0-dev.1',
        '8.0.0-dev.51',
        '8.0.0-dev.60',
      ]) {
        expect(
          kernelShipsModuleRegistrations(version),
          isFalse,
          reason: '$version predates zuraffa_core#496',
        );
      }
    });

    test('is true for every release cut after them', () {
      // The contributions merged into master after dev.60, so ANY later
      // version carries them: the gate compares against the last release
      // without them instead of guessing the next release number.
      expect(kernelShipsModuleRegistrations('8.0.0-dev.61'), isTrue);
      expect(kernelShipsModuleRegistrations('8.0.0-dev.100'), isTrue);
      expect(kernelShipsModuleRegistrations('8.0.0'), isTrue);
    });

    test('an unparsable target keeps the shipped shape', () {
      expect(kernelShipsModuleRegistrations(''), isFalse);
      expect(kernelShipsModuleRegistrations('not-a-version'), isFalse);
    });
  });

  group('kernelShipsDrainAndClose', () {
    test('is false through the last release without the drain', () {
      for (final version in <String>[
        '8.0.0-dev.1',
        '8.0.0-dev.34',
        '8.0.0-dev.40',
      ]) {
        expect(
          kernelShipsDrainAndClose(version),
          isFalse,
          reason: '$version predates zuraffa_core#345',
        );
      }
    });

    test('is true for every release cut after it', () {
      // The drain merged into master after dev.40, so ANY later version
      // carries it: the gate compares against the last release without it
      // instead of guessing the next release number.
      expect(kernelShipsDrainAndClose('8.0.0-dev.41'), isTrue);
      expect(kernelShipsDrainAndClose('8.0.0-dev.100'), isTrue);
      expect(kernelShipsDrainAndClose('8.0.0'), isTrue);
    });

    test('an unparsable target keeps the shipped shape', () {
      expect(kernelShipsDrainAndClose(''), isFalse);
      expect(kernelShipsDrainAndClose('not-a-version'), isFalse);
    });
  });

  group('virtualClockLivesInRuntime', () {
    test('is true before the proof machinery moved to testing', () {
      expect(virtualClockLivesInRuntime('8.0.0-dev.33'), isTrue);
    });

    test('is false while the clock is available only from testing', () {
      expect(virtualClockLivesInRuntime('8.0.0-dev.34'), isFalse);
      expect(virtualClockLivesInRuntime('8.0.0-dev.52'), isFalse);
    });

    test('is true again from the dev.53 runtime re-export', () {
      expect(virtualClockLivesInRuntime('8.0.0-dev.53'), isTrue);
      expect(virtualClockLivesInRuntime('8.0.0-dev.100'), isTrue);
      expect(virtualClockLivesInRuntime('8.0.0'), isTrue);
    });

    test('an unparsable target keeps the runtime shape', () {
      expect(virtualClockLivesInRuntime(''), isTrue);
      expect(virtualClockLivesInRuntime('not-a-version'), isTrue);
    });
  });

  group('kernelBarrelsFor', () {
    const runtimeOnly = <String>[kernelRuntimeBarrelUrl];
    const testingOnly = <String>[kernelTestingBarrelUrl];
    const both = <String>[kernelTestingBarrelUrl, kernelRuntimeBarrelUrl];
    final cases =
        <
          ({
            String version,
            KernelProofReference reference,
            bool referencesRuntimeTypes,
            List<String> expected,
          })
        >[
          (
            version: '8.0.0-dev.53',
            reference: KernelProofReference.none,
            referencesRuntimeTypes: true,
            expected: runtimeOnly,
          ),
          (
            version: '8.0.0-dev.33',
            reference: KernelProofReference.testingMachinery,
            referencesRuntimeTypes: true,
            expected: runtimeOnly,
          ),
          (
            version: '8.0.0-dev.34',
            reference: KernelProofReference.testingMachinery,
            referencesRuntimeTypes: false,
            expected: testingOnly,
          ),
          (
            version: '8.0.0-dev.34',
            reference: KernelProofReference.testingMachinery,
            referencesRuntimeTypes: true,
            expected: both,
          ),
          (
            version: '8.0.0-dev.34',
            reference: KernelProofReference.virtualClock,
            referencesRuntimeTypes: true,
            expected: both,
          ),
          (
            version: '8.0.0-dev.52',
            reference: KernelProofReference.virtualClock,
            referencesRuntimeTypes: true,
            expected: both,
          ),
          (
            version: '8.0.0-dev.53',
            reference: KernelProofReference.virtualClock,
            referencesRuntimeTypes: false,
            expected: runtimeOnly,
          ),
          (
            version: '8.0.0-dev.53',
            reference: KernelProofReference.virtualClock,
            referencesRuntimeTypes: true,
            expected: runtimeOnly,
          ),
          (
            version: '8.0.0-dev.53',
            reference: KernelProofReference.testingMachinery,
            referencesRuntimeTypes: false,
            expected: testingOnly,
          ),
          (
            version: '8.0.0-dev.53',
            reference: KernelProofReference.testingMachinery,
            referencesRuntimeTypes: true,
            expected: both,
          ),
        ];

    for (final case_ in cases) {
      test('${case_.version} ${case_.reference} runtimeTypes='
          '${case_.referencesRuntimeTypes}', () {
        expect(
          kernelBarrelsFor(
            coreVersion: case_.version,
            proofReference: case_.reference,
            referencesRuntimeTypes: case_.referencesRuntimeTypes,
          ),
          case_.expected,
        );
      });
    }
  });

  test('the barrel URLs are the two public kernel libraries', () {
    expect(kernelRuntimeBarrelUrl, 'package:zuraffa_core/zuraffa_core.dart');
    expect(kernelTestingBarrelUrl, 'package:zuraffa_core/testing.dart');
  });

  group('kernelReexportsZorphyAnnotation', () {
    test(
      'is false before the umbrella barrel re-exports the zorphy surface',
      () {
        for (final version in <String>[
          '8.0.0-dev.1',
          '8.0.0-dev.34',
          '8.0.0-dev.66',
          '8.0.0-dev.67',
        ]) {
          expect(
            kernelReexportsZorphyAnnotation(version),
            isFalse,
            reason: '$version predates zuraffa_core#564',
          );
        }
      },
    );

    test(
      'is true from dev.68 on (the umbrella still re-exports the surface)',
      () {
        expect(kernelReexportsZorphyAnnotation('8.0.0-dev.68'), isTrue);
        expect(kernelReexportsZorphyAnnotation('8.0.0-dev.69'), isTrue);
        expect(kernelReexportsZorphyAnnotation('8.0.0-dev.71'), isTrue);
        expect(kernelReexportsZorphyAnnotation('8.0.0-dev.72'), isTrue);
        expect(kernelReexportsZorphyAnnotation('8.0.0'), isTrue);
      },
    );

    test('compares prerelease numbers numerically, not lexically', () {
      // `dev.9` must stay below `dev.68` only if the identifiers compare as
      // numbers; a string compare would put `dev.9` after `dev.68` and flip
      // the drop for an older kernel.
      expect(kernelReexportsZorphyAnnotation('8.0.0-dev.9'), isFalse);
      expect(kernelReexportsZorphyAnnotation('8.0.0-dev.68'), isTrue);
    });

    test('an absent or unparsable target keeps the import', () {
      // Degrading to the shape that already shipped beats guessing a new one:
      // an unknown kernel must not silently drop an import it may need.
      expect(kernelReexportsZorphyAnnotation(null), isFalse);
      expect(kernelReexportsZorphyAnnotation(''), isFalse);
      expect(kernelReexportsZorphyAnnotation('not-a-version'), isFalse);
    });
  });

  group('kernelZorphyAnnotationHidesField', () {
    test('is false before dev.72', () {
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.70'), isFalse);
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.71'), isFalse);
    });

    test('is true only for the dev.72-dev.75 hide era', () {
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.72'), isTrue);
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.73'), isTrue);
      // dev.75 is the last kernel with a bare `Field` to hide; from dev.76
      // the class no longer exists (zorphy 5.0.0 renamed it
      // `ZorphyDescriptorField`, #2682) and the umbrella hides nothing again
      // while re-exporting the renamed descriptor unqualified. Keeping the
      // gate true past the era would emit a direct
      // `package:zorphy_annotation` import the umbrella already covers —
      // `unnecessary_import` and fatal under `--fatal-infos`.
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.75'), isTrue);
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.76'), isFalse);
      expect(kernelZorphyAnnotationHidesField('8.0.0-dev.77'), isFalse);
    });

    test('an absent or unparsable target answers false', () {
      expect(kernelZorphyAnnotationHidesField(null), isFalse);
      expect(kernelZorphyAnnotationHidesField(''), isFalse);
      expect(kernelZorphyAnnotationHidesField('not-a-version'), isFalse);
    });
  });

  group('kernelShipsFileWalPersistence', () {
    test('is false before dev.72', () {
      expect(kernelShipsFileWalPersistence('8.0.0-dev.70'), isFalse);
      expect(kernelShipsFileWalPersistence('8.0.0-dev.71'), isFalse);
    });

    test('is true from dev.72 on', () {
      expect(kernelShipsFileWalPersistence('8.0.0-dev.72'), isTrue);
      expect(kernelShipsFileWalPersistence('8.0.0-dev.73'), isTrue);
    });

    test('an absent or unparsable target answers false', () {
      expect(kernelShipsFileWalPersistence(null), isFalse);
      expect(kernelShipsFileWalPersistence(''), isFalse);
      expect(kernelShipsFileWalPersistence('not-a-version'), isFalse);
    });
  });

  group('zorphyRootAnnotationUri', () {
    test('uses the umbrella barrel between dev.68 and dev.71', () {
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.68'),
        'package:zuraffa_core/zuraffa_core.dart',
      );
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.71'),
        'package:zuraffa_core/zuraffa_core.dart',
      );
    });

    test('uses the annotation package before dev.68 and in the hide era', () {
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.67'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
      // dev.72-dev.75: the umbrella hides `Field`, which a generated
      // `.zorphy.dart` part names, so the root imports the annotation
      // package directly.
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.72'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.73'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.75'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
    });

    test('returns to the umbrella barrel from dev.76', () {
      // From dev.76 the bare `Field` is gone (zorphy 5.0.0 renamed it
      // `ZorphyDescriptorField`, #2682) and the umbrella re-exports the
      // renamed descriptor unqualified, so a direct annotation import is
      // redundant and fatal under `--fatal-infos`.
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.76'),
        'package:zuraffa_core/zuraffa_core.dart',
      );
      expect(
        zorphyRootAnnotationUri('8.0.0-dev.77'),
        'package:zuraffa_core/zuraffa_core.dart',
      );
    });

    test('an absent or unparsable target keeps the annotation import', () {
      expect(
        zorphyRootAnnotationUri(null),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
      expect(
        zorphyRootAnnotationUri('not-a-version'),
        'package:zorphy_annotation/zorphy_annotation.dart',
      );
    });
  });
}
