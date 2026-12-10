import 'dart:io';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Re-emits the `zuraffa` facade from a kernel checkout into [args][1].
///
/// ```sh
/// dart run tool/regen_facade.dart <core-root> <zuraffa-lib-dir>
/// ```
///
/// The emitted facade IS the released one (AGENTS rule 6: Layer 3 ships no
/// hand-written `lib/`), so this is the only supported way to refresh it.
void main(List<String> args) {
  final coreRoot = Directory(args[0]);
  final out = Directory(args[1]);
  final manifest = ManifestReader(
    coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
  ).read();
  var written = 0;
  for (final operation in ZuraffaPackageEmitter().emit(manifest)) {
    final file = File('${out.path}/${operation.path}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(operation.content!);
    written++;
  }
  stdout.writeln('emitted $written file(s) under ${out.path}');
}
