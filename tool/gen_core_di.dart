// One-off generation driver: emits the zuraffa_core DI set into a checkout.
//
// Usage: dart run tool/gen_core_di.dart <core-checkout-path> <coreVersion>
import 'dart:io';

import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln(
      'usage: dart run tool/gen_core_di.dart <core-checkout-path> <coreVersion>',
    );
    exitCode = 2;
    return;
  }
  final root = Directory(args[0]);
  if (!File('${root.path}/pubspec.yaml').existsSync()) {
    stderr.writeln('error: pubspec.yaml not found under ${root.path}');
    exitCode = 2;
    return;
  }
  final coreVersion = args[1];
  final ops = const DiBootstrapFactory().emitCoreDi(coreVersion: coreVersion);
  for (final op in ops) {
    final file = File('${root.path}/${op.path}');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(op.content!);
    stdout.writeln('wrote ${op.path} (${op.content!.length} bytes)');
  }
}
