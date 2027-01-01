import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_fake_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/mock/port_spec.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';

/// Pairing test for `port_fake_emitter_helpers.dart` (AGENTS.md rule 11): the
/// `_scriptedMethod` / `_abortGuard` extension moved here from
/// `port_fake_emitter.dart` by the #2558 module-size decomposition, and is
/// still exercised through `FakePortEmitter.fakeLibrary`.
void main() {
  test('FakePortEmitter.fakeLibrary exercises the split method emitters', () {
    const emitter = FakePortEmitter(
      port: PortSpec(
        name: 'HttpTransport',
        libraryUri: 'package:shop_app/src/ports/http_transport.dart',
        imports: {'Result': SpecUrls.zuraffaCore},
        members: [
          PortMemberSpec(
            name: 'send',
            kind: PortMemberKind.method,
            returnType: 'Future<void>',
            parameters: [],
          ),
        ],
      ),
    );
    final library = emitter.fakeLibrary();
    expect(library, isNotNull);
  });
}
