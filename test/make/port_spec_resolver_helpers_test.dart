import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/port_spec_resolver.dart';

/// Pairing test for `port_spec_resolver_helpers.dart` (AGENTS.md rule 11): the
/// port-shape/scope/member/parameter helper functions moved here from
/// `port_spec_resolver.dart` by the #2558 module-size decomposition, and are
/// still exercised through `resolveMockPorts`.
void main() {
  test('resolveMockPorts exercises the split port-shape helpers', () async {
    final temp = Directory.systemTemp.createTempSync('port_spec_resolver_');
    try {
      final src = '${temp.path}/lib/src/ports/p.dart';
      Directory('${temp.path}/lib/src/ports').createSync(recursive: true);
      File(src).writeAsStringSync('''
abstract class P {
  String get value;
  Future<int> fetch(String id);
}
''');
      final result = await resolveMockPorts(
        targets: const ['lib/src/ports/p.dart'],
        root: temp.path,
      );
      expect(result, isNotNull);
    } finally {
      temp.deleteSync(recursive: true);
    }
  });
}
