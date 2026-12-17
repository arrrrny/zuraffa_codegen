import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The three emitted X-Ray files, keyed by path.
Map<String, String> xrayFiles() => <String, String>{
  for (final operation in const XraySeamFactory().emit(
    appName: 'demo_app',
    coreVersion: '8.0.0-dev.34',
  ))
    operation.path: operation.content!,
};

/// The emitted seam library.
String xraySeam() => xrayFiles()[XraySeamFactory.seamPath]!;

/// The emitted E2E test client.
String xrayTestClient() => xrayFiles()[XraySeamFactory.testClientPath]!;

/// The emitted E2E suite.
String xrayTestSuite() => xrayFiles()[XraySeamFactory.testPath]!;
