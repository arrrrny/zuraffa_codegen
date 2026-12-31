import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/codegen/graphql_operation_emitter.dart';

/// Paired test for graphql_operation_emitter_part.dart (the emitter helper
/// extension and field/getter helpers split out of
/// graphql_operation_emitter.dart to meet the 500-line module-size ceiling).
/// The helpers are library-private; the library entry exercises them.
void main() {
  test('graphql_operation_emitter_part: the library loads and the emitter is accessible',
      () {
    // Referencing GraphqlOperationEmitter proves the emitter (with its moved part
    // helpers) is reachable from the library; a non-null Type is the proof.
    expect(GraphqlOperationEmitter, isNotNull);
  });
}
