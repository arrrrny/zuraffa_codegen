import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_support_emitters.dart';

/// Golden for the emitted HTTP-JSON transport library that
/// [SyncFactory.httpJsonLibrary] produces, folded with
/// [SyncHttpJsonSupportEmitters] (the `_headersFor`, `_send`, `_dispatch`,
/// `_rejectCleartextCredentials`, `_carriesCredentials`, `_statusFailure`,
/// `_retryAfter`, `_parseHttpDate`, `_keyFromWire`, `_keyFailure` and `close`
/// method bodies).
///
/// Every mutation in the support emitters' method bodies or their construction
/// changes these emitted bytes, so it fails here instead of passing silently.
void main() {
  const factory = SyncFactory();
  final emitted = CodeBuilderFactory.emit(factory.httpJsonLibrary());
  final golden = File('test/self_host/fixtures/sync_http_json_library.golden');

  test('the HTTP-JSON transport library matches its golden byte-for-byte', () {
    expect(golden.existsSync(), isTrue, reason: 'missing golden');
    expect(
      emitted,
      golden.readAsStringSync(),
      reason:
          'emitted HTTP-JSON library differs from the golden — a support '
          'emitter source mutation changed the output',
    );
  });
}
