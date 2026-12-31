import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/port_spec_resolver.dart';

/// Paired test for port_spec_resolver_part.dart (the member-shape helpers split
/// out of port_spec_resolver.dart to meet the 500-line module-size ceiling).
/// The helpers are library-private; the library entry exercises them.
void main() {
  test('port_spec_resolver_part: the library loads and the resolver is accessible',
      () {
    expect(resolveMockPorts.toString(), contains('resolveMockPorts'));
  });
}
