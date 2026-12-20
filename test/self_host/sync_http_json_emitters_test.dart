import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_emitters.dart';

/// Pairing test for [SyncHttpJsonEmitters] (AGENTS.md rule 11): the extension is the
/// HTTP-JSON module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.httpJsonPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('httpJsonLibrary is exactly the emitted HTTP-JSON module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.httpJsonLibrary()));
  });

  test('the HTTP-JSON module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('HttpJsonSyncTransport'));
    expect(factory.httpJsonClass().name, 'HttpJsonSyncTransport');
    expect(body, contains('Duration(seconds: 30)'));
    expect(body, contains("message: 'sync pull answered a non-list entries',"));
  });

  test('the default clock is the shared capability provider (ZFA002)', () {
    // A private `ClockService` implementation emitted beside the transport
    // was a ZFA002 finding: a concrete provider must live under a
    // `providers/` segment (arrrrny/zuraffa_codegen#1179). The transport now
    // reuses the capability axis' provider instead of declaring its own.
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, isNot(contains('_SystemClock')));
    expect(
      body,
      contains("import '../data/providers/system_clock_provider.dart';"),
    );
    expect(body, contains('_clock = clock ?? const SystemClockProvider()'));
  });
}
