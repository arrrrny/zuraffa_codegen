// One-off generation driver: emits the zuraffa_core DI set into a checkout.
//
// Usage: dart run tool/gen_core_di.dart <core-checkout-path> <coreVersion>
import 'dart:io';

import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

void main(List<String> args) {
  final root = Directory(args[0]);
  final coreVersion = args[1];
  final ops = const DiBootstrapFactory().emitCoreDi(coreVersion: coreVersion);
  for (final op in ops) {
    final file = File('${root.path}/${op.path}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(op.content!);
    stdout.writeln('wrote ${op.path} (${op.content!.length} bytes)');
  }
}
