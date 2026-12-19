import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/kernel_barrels.dart';

/// Pins where the kernel's proof machinery lives, because the answer decides
/// which barrel a generated file imports and both wrong answers are fatal:
/// importing the runtime barrel on `dev.34`+ leaves the symbol undefined, and
/// importing the testing barrel below `dev.34` makes the import unused.
///
/// The split is kernel #294/#302: through `dev.33` the proof types were
/// exported from the runtime barrels; from `dev.34` they live in
/// `package:zuraffa_core/testing.dart` only.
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

  group('kernelBarrelsFor', () {
    test('a file naming no proof type always takes the runtime barrel', () {
      for (final version in <String>['8.0.0-dev.33', '8.0.0-dev.34']) {
        expect(
          kernelBarrelsFor(
            coreVersion: version,
            referencesProofMachinery: false,
          ),
          <String>[kernelRuntimeBarrelUrl],
        );
      }
    });

    test('below dev.34 a proof file still takes the runtime barrel only', () {
      expect(
        kernelBarrelsFor(
          coreVersion: '8.0.0-dev.33',
          referencesProofMachinery: true,
        ),
        <String>[kernelRuntimeBarrelUrl],
      );
    });

    test('on dev.34+ a proof file takes the testing barrel', () {
      expect(
        kernelBarrelsFor(
          coreVersion: '8.0.0-dev.34',
          referencesProofMachinery: true,
          referencesRuntimeTypes: false,
        ),
        <String>[kernelTestingBarrelUrl],
      );
    });

    test('a proof file that also names runtime types takes both, sorted', () {
      expect(
        kernelBarrelsFor(
          coreVersion: '8.0.0-dev.34',
          referencesProofMachinery: true,
        ),
        <String>[kernelTestingBarrelUrl, kernelRuntimeBarrelUrl],
        reason:
            'an import sorter expects testing.dart before '
            'zuraffa_core.dart',
      );
    });
  });

  test('the barrel URLs are the two public kernel libraries', () {
    expect(kernelRuntimeBarrelUrl, 'package:zuraffa_core/zuraffa_core.dart');
    expect(kernelTestingBarrelUrl, 'package:zuraffa_core/testing.dart');
  });
}
