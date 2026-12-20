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

  test('the HTTP-JSON module narrows the cleartext refusal to credentials', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('static const Set<String> _credentialHeaders'));
    expect(body, contains("'authorization',"));
    expect(body, contains("'proxy-authorization',"));
    expect(body, contains("'cookie',"));
    expect(body, contains("'x-api-key',"));
    expect(body, contains('_endpoint.userInfo.isNotEmpty'));
    expect(body, contains('_credentialHeaders.contains(name.toLowerCase())'));
    expect(
      body,
      contains('request.followRedirects = !_carriesCredentials(headers);'),
    );
    expect(body, isNot(contains('request.followRedirects = headers.isEmpty;')));
  });

  test('the HTTP-JSON module hoists and validates the HTTP-date pattern', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('static final RegExp _httpDatePattern'));
    expect(
      body,
      contains('final match = _httpDatePattern.firstMatch(value.trim());'),
    );
    expect(body, isNot(contains('final match = RegExp(')));
    expect(body, contains('date.month != month'));
    expect(body, contains('date.day != day'));
    expect(body, contains('date.hour != hour'));
  });

  test('the HTTP-JSON module keeps repeated query parameters', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('queryParameters: <String, Object>{'));
    expect(body, contains('..._endpoint.queryParametersAll,'));
    expect(body, contains("'cursor': <String>[cursor],"));
    expect(body, isNot(contains('..._endpoint.queryParameters,')));
  });

  test('the HTTP-JSON module rejects a duplicate pull key', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('if (patches.containsKey(decodedKey)) {'));
    expect(body, contains("code: 'sync.pull.duplicate',"));
  });

  test('the HTTP-JSON module catches both push encoders', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('encodedKey = _encodeKey(entry.key);'));
    expect(body, contains("code: 'sync.push.key',"));
    expect(body, contains('encodedPatch = _encodePatch(entry.value);'));
    expect(body, contains("code: 'sync.push.patch',"));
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
