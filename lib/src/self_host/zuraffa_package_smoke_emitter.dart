part of 'zuraffa_package_emitter.dart';

/// One compiling assertion per probe-able capability provider, so the
/// emitted smoke test exercises only symbols the emitted facade declares.
///
/// A provider is absent when its constructor needs a caller-supplied value
/// (`VirtualClockProvider(nowMs)`, `SeededRandomIdProvider(seed)`,
/// `PersistedSessionProvider(tokens)`) and its no-arg sibling carries the
/// capability's probe instead; an absent provider is still emitted, just not
/// asserted.
const Map<CapabilityProvider, String> _kProviderProbes =
    <CapabilityProvider, String>{
      CapabilityProvider.systemClock:
          'expect(const SystemClockProvider().now(), isA<DateTime>());',
      CapabilityProvider.uuidRandomId:
          'expect(const UuidRandomIdProvider().nextId(), isA<String>());',
      CapabilityProvider.sha256CryptoHash:
          'expect(const Sha256CryptoHashProvider().sha256(<int>[1, 2, 3]), '
          'isA<String>());',
      CapabilityProvider.mapI18n:
          "expect(MapI18nProvider(<String, String>{'k': 'v'}).t('k'), 'v');",
      CapabilityProvider.inMemorySession:
          "expect(InMemorySessionProvider().read('k'), isNull);",
      CapabilityProvider.processIdempotencyOwner:
          'expect(ProcessIdempotencyOwnerProvider().ownerId, isNotEmpty);\n'
          'expect(\n'
          '  ProcessIdempotencyOwnerProvider.resolveBootId(\n'
          '    isLinux: false,\n'
          '    isMacOS: true,\n'
          '    sysctl: (executable, arguments) {\n'
          "      expect(executable, 'sysctl');\n"
          "      expect(arguments, <String>['-n', 'kern.bootsessionuuid']);\n"
          "      return 'mac-boot';\n"
          '    },\n'
          '  ),\n'
          "  'mac-boot',\n"
          ');',
      CapabilityProvider.inMemoryKeyValueStore:
          "expect(InMemoryKeyValueStoreProvider().watch('k'), "
          'isA<ZfaSignal<Object?>>());',
    };

/// The emitted smoke test of [ZuraffaPackageEmitter].
extension ZuraffaPackageSmokeTestEmitter on ZuraffaPackageEmitter {
  /// The emitted `test/smoke_test.dart`: passing tests that import the facade
  /// barrel, so the package's own `dart test` is green (issue #128). It asserts
  /// the curated core surface (`ZfaContext.root()`) and exercises one real
  /// emitted symbol per probe-able [providers] entry ([_kProviderProbes]), so
  /// the test proves the facade surface the axis factories compose rather than
  /// core alone — and never names a provider the manifest did not emit. The
  /// probe set is empty unless the capability axis is part of [axes]: a probe
  /// names a symbol only that axis emits (issue #201).
  ///
  /// On top of the probes it carries the durable acceptance (issue #377): one
  /// durable task runs end-to-end against an in-memory task journal, is killed
  /// at a fault-injected checkpoint write, is resumed by a new owner from the
  /// journal, and completes exactly once; a second task asserts a committed
  /// phase's compensation ran. It is deterministic by construction
  /// ([_kDurableTests] runs under `ZfaVirtualClock`) and names the durable
  /// runtime surface plus the facade's curated re-exports. On kernels where the
  /// clock is testing-only it also requires the testing axis; dev.53's runtime
  /// re-export removes that requirement.
  String _smokeTest(
    Manifest manifest,
    Set<SelfHostAxis> axes,
    List<CapabilityProvider> providers,
  ) {
    final probes = axes.contains(SelfHostAxis.capability)
        ? providers
              .map((provider) => _kProviderProbes[provider])
              .nonNulls
              .toList(growable: false)
        : const <String>[];
    // Between dev.34 and dev.52 the clock is reachable only through
    // `package:zuraffa_testing.dart`, which the testing axis emits. Dev.53
    // re-exported it from the runtime barrel (kernel #421), so the durable
    // acceptance needs no testing axis on that surface.
    final clockInTesting = !virtualClockLivesInRuntime(manifest.coreVersion);
    final hasTestingAxis = axes.contains(SelfHostAxis.testing);
    final emitDurableAcceptance = !clockInTesting || hasTestingAxis;
    // The kill-resume assertion follows the target kernel's runtime conversion:
    // dev.73+ returns a typed AppFailure Err, older kernels propagate the
    // StateError (issue #2743).
    final typedRuntime =
        Version.parse(manifest.coreVersion) >= Version.parse('8.0.0-dev.73');
    final durableAcceptance = typedRuntime
        ? _kDurableTests.replaceFirst(
            _kKillResumeAssertionLegacy,
            _kKillResumeAssertionModern,
          )
        : _kDurableTests;

    final lines = <String>[
      _header(manifest.coreVersion),
      '',
      "import 'package:test/test.dart';",
      // The facade barrel re-exports the full kernel runtime and durable
      // barrels (#553), so importing them here too is an `unnecessary_import`
      // under `--fatal-infos`.
      "import '${SpecUrls.zuraffa}';",
      // Testing symbols come through the facade's own testing barrel, never a
      // direct `package:zuraffa_core/testing.dart` import: a Layer 3 consumer
      // sees one facade surface, and the direct kernel import is what the
      // facade exists to hide (zuraffa_codegen#619).
      if (clockInTesting && hasTestingAxis)
        "import 'package:zuraffa/zuraffa_testing.dart';",
      '',
      'void main() {',
      "  test('the facade exposes the curated core surface', () {",
      '    expect(ZfaContext.root(), isA<ZfaContext>());',
      '  });',
      if (probes.isNotEmpty) ...[
        '',
        "  test('the facade wires the emitted axis providers', () {",
        for (final probe in probes) '    $probe',
        '  });',
      ],
      if (emitDurableAcceptance) ...[
        durableAcceptance,
        '}',
        _kDurableSupport,
      ] else
        '}',
      '',
    ];
    return lines.join('\n');
  }
}
