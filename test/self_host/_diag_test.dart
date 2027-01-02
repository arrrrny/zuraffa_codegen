import 'dart:io';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_adapter_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
void main() {
  test('diag', () {
    final f = const PersistenceFactory();
    final s = f.emitAdapter('8.0.0-dev.72', PersistenceMechanism.inMemory, coreTarget: false);
    File('/tmp/persist72.txt').writeAsStringSync(s);
  });
}
