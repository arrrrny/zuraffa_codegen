import 'package:zuraffa_codegen/src/app/xray_seam_factory.dart';

/// The emitted seam root plus its five parts, joined — shared by the emitter
/// tests so the root+parts split is read once (zuraffa_codegen#1870).
String seam() {
  final operations = XraySeamFactory().emit(
    appName: 'demo_app',
    coreVersion: '8.0.0-dev.38',
  );
  return operations
      .where(
        (operation) =>
            operation.path == XraySeamFactory.seamPath ||
            operation.path.startsWith('lib/src/xray/zfa_xray/'),
      )
      .map((operation) => operation.content!)
      .join('\n');
}
