import 'package:zuraffa_core/zuraffa_core.dart';

/// The Layer 3 layer spec shared by the testing-factory part tests.
ZfaLayerSpec testingSpec() => ZfaLayerSpec.fromTrusted(
  publicExports: const <String>[],
  persistence: ZfaPersistenceDescriptor.inMemory(),
  capabilities: const <ZfaCapabilityDescriptor>[ZfaCapabilityDescriptor.clock],
  links: ZfaLinkDescriptor.inProcess,
  diContract: ZfaDiBootstrapDescriptor.fromTrusted(
    entrypoint: 'bootstrap',
    singletonPolicy: ZfaSingletonPolicy.eager(),
    recoveryPolicy: ZfaRecoveryPolicy.recoverOnStartup(),
  ),
  testingContract: ZfaTestingContract.fromTrusted(
    injectFakes: true,
    deterministicClock: true,
  ),
  flutterBridge: ZfaWidgetBridgeDescriptor.fromTrusted(
    mountPoint: 'app',
    hotReload: true,
  ),
);
