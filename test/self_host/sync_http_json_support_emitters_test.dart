import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/capability_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_support_emitters.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/zuraffa_core_gate.dart';

/// Runs [suite] in a throwaway package holding the CURRENTLY EMITTED
/// HTTP-JSON transport, so the emitted bytes are executed rather than only
/// asserted. The package resolves the transport's dependencies
/// (zuraffa_core, http, zorphy, zorphy_annotation) from this checkout's pub
/// cache — the versions the repo compiles against — and runs [suite] with
/// `dart test`. Returns the child process result; the caller fails on a
/// non-zero exit quoting the child output.
///
/// This is the bug-mode reproduction for #2039: a fragment assertion pins the
/// emitted text, but only this executes the emitted `_statusFailure`/`_send`
/// against real status codes.
Future<ProcessResult> _runEmittedSuite(String fileName, String suite) async {
  final coreRoot = resolvedPackageRoot('zuraffa_core');
  final httpRoot = resolvedPackageRoot('http');
  final zorphyRoot = resolvedPackageRoot('zorphy');
  final zorphyAnnotationRoot = resolvedPackageRoot('zorphy_annotation');
  if (coreRoot == null ||
      httpRoot == null ||
      zorphyRoot == null ||
      zorphyAnnotationRoot == null) {
    fail(
      'could not resolve zuraffa_core/http/zorphy/zorphy_annotation from '
      '.dart_tool/package_config.json — the behavioral gate needs all four',
    );
  }

  final temp = await Directory.systemTemp.createTemp('zcg_2039_');
  addTearDown(() => temp.delete(recursive: true));

  // The emitted transport imports the capability axis' clock provider
  // relatively (#1179), so the throwaway package carries it at that path.
  final library = CodeBuilderFactory.emit(SyncFactory().httpJsonLibrary());
  final clockOps = const CapabilityFactory().emit(
    coreVersion: '8.0.0-dev.70',
    providers: const <CapabilityProvider>[CapabilityProvider.systemClock],
  );
  Future<void> write(String relative, String content) async {
    final file = File('${temp.path}/$relative');
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  await write('pubspec.yaml', '''
name: l3_sync_behavior
publish_to: none
environment:
  sdk: $emittedSdkConstraint
dependencies:
  zuraffa_core: any
  zorphy_annotation: any
  http: any
  test: any
dependency_overrides:
  zuraffa_core:
    path: ${coreRoot.path}
  http:
    path: ${httpRoot.path}
  zorphy:
    path: ${zorphyRoot.path}
  zorphy_annotation:
    path: ${zorphyAnnotationRoot.path}
''');
  await write('lib/src/sync/http_json_sync_transport.dart', library);
  for (final op in clockOps) {
    await write(op.path, op.content!);
  }
  await write('test/$fileName', suite);

  final pubCache = Platform.environment['PUB_CACHE'];
  final env = <String, String>{
    if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
  };
  final get = await Process.run(
    Platform.resolvedExecutable,
    const <String>['pub', 'get'],
    workingDirectory: temp.path,
    environment: env,
  );
  if (get.exitCode != 0) {
    fail(
      'dart pub get failed in the throwaway package:\n'
      '${get.stdout}\n${get.stderr}',
    );
  }
  return Process.run(
    Platform.resolvedExecutable,
    <String>['test', 'test/$fileName'],
    workingDirectory: temp.path,
    environment: env,
  );
}

/// The #2039 redirect reproduction, executed: the emitted transport is pointed
/// at a client that answers 302/307 without following (the credential-bearing
/// shape, where the transport sets `followRedirects = false`). Pre-fix both
/// come back as a retryable `NetworkFailure`; the fix must return
/// `UnexpectedFailure` with code `sync.transport.redirect`.
const String _redirectSuite = r'''
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_sync_behavior/src/sync/http_json_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

/// Answers the given status without following, so a 3xx the transport chose
/// not to follow reaches `_statusFailure` as a 3xx.
final class StaticStatusClient extends http.BaseClient {
  StaticStatusClient(this.status);
  final int status;
  final List<String> authorizations = <String>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    authorizations.add(request.headers['authorization'] ?? '');
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{"cursor": null, "entries": []}')),
      status,
      headers: const <String, String>{'location': '/elsewhere'},
      request: request,
    );
  }
  @override
  void close() {}
}

HttpJsonSyncTransport<Doc, String> _transport(http.Client client) =>
    HttpJsonSyncTransport<Doc, String>(
      Uri.parse('https://example.test'),
      '/items',
      client: client,
      authorize: () async => 'credential',
      encodeKey: (key) => key,
      encodePatch: (patch) => patch.toWire(),
      decodePatch: (json) => DocPatch(Map<String, Object?>.from(json as Map)),
    );

void _expectRedirect(Result<ZfaSyncPull<Doc, String>, AppFailure> result) {
  final failure = result.errorOrNull;
  expect(failure, isNotNull, reason: 'a 3xx must be a typed failure, not a throw');
  expect(failure!.code, 'sync.transport.redirect');
  expect(
    failure,
    isNot(isA<NetworkFailure>()),
    reason: 'a redirect is not retryable, so it must not be a NetworkFailure',
  );
}

void main() {
test('a 302 answers sync.transport.redirect, never a network failure',
    () async {
  final transport = _transport(StaticStatusClient(302));
  _expectRedirect(await transport.remotePatches());
});

test('a 307 answers sync.transport.redirect, never a network failure',
    () async {
  final transport = _transport(StaticStatusClient(307));
  _expectRedirect(await transport.remotePatches());
});
}
''';

/// The #2039 401 reproduction, executed: the first pull is answered 401 with
/// the expired token, the retry with the refreshed token must succeed, and
/// `onUnauthorized` must fire exactly once BETWEEN the first 401 and that
/// retry — the signal a caching token provider needs to drop the expired
/// token. Pre-fix the transport has no such hook, so this does not compile.
const String _unauthorizedSuite = r'''
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_sync_behavior/src/sync/http_json_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

/// 401 on the first pull, then a clean empty pull; records every
/// authorization header in call order so the retry's token is visible.
final class FlakyClient extends http.BaseClient {
  FlakyClient(this.log);
  final List<String> log;
  int _calls = 0;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final auth = request.headers['authorization'] ?? '';
    log.add('request:${_calls + 1}:$auth');
    _calls++;
    if (_calls == 1) {
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode('{}')),
        401,
        request: request,
      );
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{"cursor": null, "entries": []}')),
      200,
      request: request,
    );
  }
  @override
  void close() {}
}

void main() {
test('onUnauthorized fires once between the 401 and the retry authorize',
    () async {
  final log = <String>[];
  var calls = 0;
  final transport = HttpJsonSyncTransport<Doc, String>(
    Uri.parse('https://example.test'),
    '/items',
    client: FlakyClient(log),
    authorize: () async {
      calls++;
      final token = calls == 1 ? 'expired' : 'fresh';
      log.add('authorize:$token');
      return token;
    },
    onUnauthorized: () async => log.add('onUnauthorized'),
    encodeKey: (key) => key,
    encodePatch: (patch) => patch.toWire(),
    decodePatch: (json) => DocPatch(Map<String, Object?>.from(json as Map)),
  );

  final result = await transport.remotePatches();

  expect(
    result.isOk,
    isTrue,
    reason: 'the retry with the refreshed token succeeds',
  );
  expect(
    log,
    <String>[
      'authorize:expired',
      'request:1:Bearer expired',
      'onUnauthorized',
      'authorize:fresh',
      'request:2:Bearer fresh',
    ],
    reason: 'onUnauthorized runs exactly once, between the 401 and the retry',
  );
});
}
''';

/// The #2129 bug reproduction, executed against the emitted transport: a
/// non-primitive key round-trips when decodeKey is supplied; a decodeKey
/// that answers null or throws becomes a typed sync.pull.key failure (never
/// a raw throw); omitting decodeKey keeps the `key is K` behavior in both
/// directions (a String key still pulls, a Map key still fails).
const String _decodeKeySuite = r'''
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_sync_behavior/src/sync/http_json_sync_transport.dart';

/// A composite key: the wire form is a Map, so `key is K` is false on the
/// wire and only decodeKey can rebuild it.
final class AccountKey {
  const AccountKey(this.id, this.region);
  final String id;
  final String region;
  @override
  bool operator ==(Object other) =>
      other is AccountKey && other.id == id && other.region == region;
  @override
  int get hashCode => Object.hash(id, region);
  @override
  String toString() => 'AccountKey($id/$region)';

  static Object? toWire(AccountKey key) =>
      <String, Object?>{'id': key.id, 'region': key.region};

  static AccountKey? fromWire(Object? json) {
    if (json is! Map) return null;
    final map = Map<String, Object?>.from(json);
    final id = map['id'];
    final region = map['region'];
    if (id is! String || region is! String) return null;
    return AccountKey(id, region);
  }
}

final class Doc implements ZorphyEntityBase<AccountKey> {
  const Doc(this.id);
  final AccountKey id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': AccountKey.toWire(id)};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => target;
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

final class StringDoc implements ZorphyEntityBase<String> {
  const StringDoc(this.id);
  final String id;
  @override
  bool operator ==(Object other) => other is StringDoc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'StringDoc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class StringDocPatch implements ZorphyPatch<StringDoc> {
  const StringDocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  StringDoc apply(StringDoc target) => target;
  @override
  ZorphyPatch<StringDoc> compose(covariant ZorphyPatch<StringDoc> next) => this;
  @override
  ZorphyPatch<StringDoc> invert(StringDoc before) =>
      const StringDocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths =>
      changes.keys.map((key) => '/$key').toSet();
}

/// Answers one canned 200 pull envelope.
final class PullClient extends http.BaseClient {
  PullClient(this.body);
  final String body;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(body)),
        200,
        request: request,
      );
  @override
  void close() {}
}

HttpJsonSyncTransport<Doc, AccountKey> _accountTransport(
  http.Client client, {
  AccountKey? Function(Object? json)? decodeKey,
}) =>
    HttpJsonSyncTransport<Doc, AccountKey>(
      Uri.parse('https://example.test'),
      '/items',
      client: client,
      encodeKey: AccountKey.toWire,
      encodePatch: (patch) => patch.toWire(),
      decodePatch: (json) => DocPatch(Map<String, Object?>.from(json as Map)),
      decodeKey: decodeKey,
    );

HttpJsonSyncTransport<StringDoc, String> _stringTransport(http.Client client) =>
    HttpJsonSyncTransport<StringDoc, String>(
      Uri.parse('https://example.test'),
      '/items',
      client: client,
      encodeKey: (key) => key,
      encodePatch: (patch) => patch.toWire(),
      decodePatch: (json) =>
          StringDocPatch(Map<String, Object?>.from(json as Map)),
    );

String _envelope(Object? keyWire) => jsonEncode(<String, Object?>{
      'cursor': null,
      'entries': <Object?>[
        <String, Object?>{
          'key': keyWire,
          'patch': <String, Object?>{'id': keyWire},
        },
      ],
    });

void main() {
  test('a non-primitive key round-trips through decodeKey', () async {
    final transport = _accountTransport(
      PullClient(_envelope(<String, Object?>{'id': 'a1', 'region': 'eu'})),
      decodeKey: AccountKey.fromWire,
    );
    final result = await transport.remotePatches();
    expect(
      result is Ok<ZfaSyncPull<Doc, AccountKey>, AppFailure>,
      isTrue,
      reason: 'a key decoded by decodeKey must pull',
    );
    final patches =
        (result as Ok<ZfaSyncPull<Doc, AccountKey>, AppFailure>).value.patches;
    expect(patches.keys, <AccountKey>[const AccountKey('a1', 'eu')]);
  });

  test('a decodeKey that answers null answers sync.pull.key', () async {
    final transport = _accountTransport(
      PullClient(_envelope(<String, Object?>{'id': 'a1', 'region': 'eu'})),
      decodeKey: (json) => null,
    );
    final result = await transport.remotePatches();
    expect(
      result is Ok<ZfaSyncPull<Doc, AccountKey>, AppFailure>,
      isFalse,
      reason: 'a null decode must not yield a patch',
    );
    final failure = result.errorOrNull;
    expect(failure, isNotNull);
    expect(failure!.code, 'sync.pull.key');
  });

  test('a throwing decodeKey never escapes remotePatches: sync.pull.key',
      () async {
    final transport = _accountTransport(
      PullClient(_envelope(<String, Object?>{'id': 'a1', 'region': 'eu'})),
      decodeKey: (json) => throw StateError('boom'),
    );
    Result<ZfaSyncPull<Doc, AccountKey>, AppFailure> result;
    try {
      result = await transport.remotePatches();
    } catch (error) {
      fail('a throwing decodeKey escaped remotePatches: $error');
    }
    final failure = result.errorOrNull;
    expect(failure, isNotNull);
    expect(failure!.code, 'sync.pull.key');
  });

  test('omitting decodeKey still decodes a key that is already a K',
      () async {
    final transport = _stringTransport(
      PullClient(_envelope('doc-1')),
    );
    final result = await transport.remotePatches();
    expect(
      result is Ok<ZfaSyncPull<StringDoc, String>, AppFailure>,
      isTrue,
      reason: 'a wire key that is a K must still pull without decodeKey',
    );
    final patches =
        (result as Ok<ZfaSyncPull<StringDoc, String>, AppFailure>).value.patches;
    expect(patches.keys, <String>['doc-1']);
  });

  test('omitting decodeKey still rejects a non-K wire key with sync.pull.key',
      () async {
    final transport = _stringTransport(
      PullClient(_envelope(<String, Object?>{'id': 'a1'})),
    );
    final result = await transport.remotePatches();
    expect(
      result is Ok<ZfaSyncPull<StringDoc, String>, AppFailure>,
      isFalse,
      reason: 'a non-K wire key must still fail without decodeKey',
    );
    final failure = result.errorOrNull;
    expect(failure, isNotNull);
    expect(failure!.code, 'sync.pull.key');
  });
}
''';

/// #2187 reproduction, executed against the emitted transport.
///
/// The discriminating utf8 case serves UTF-8 bytes under a
/// `charset=iso-8859-1` label, so the unfixed `jsonDecode(response.body)`
/// mojibakes them while the fixed `jsonDecode(utf8.decode(
/// response.bodyBytes))` returns the exact string — this forces the
/// body-vs-bodyBytes divergence the fix removes (the resolved http version's
/// no-charset default is already utf8 and would mask the bug). The remaining
/// cases are negative controls proving the fix leaves unchanged behavior
/// alone. The case-insensitive Authorization dedupe is pinned at the source by
/// the fragment test: the http request layer normalizes header case, so the
/// duplicate never survives into the request the transport observes.
const String _utf8AuthSuite = r'''
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:l3_sync_behavior/src/sync/http_json_sync_transport.dart';

final class Doc implements ZorphyEntityBase<String> {
  const Doc({required this.id});
  final String id;
  @override
  bool operator ==(Object other) => other is Doc && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => 'Doc($id)';
  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) =>
      <String, Object?>{'id': id};
}

final class DocPatch implements ZorphyPatch<Doc> {
  const DocPatch(this.changes);
  final Map<String, Object?> changes;
  @override
  bool get isEmpty => changes.isEmpty;
  @override
  bool get isNotEmpty => !isEmpty;
  @override
  Doc apply(Doc target) => Doc(id: changes['id'] as String? ?? target.id);
  @override
  ZorphyPatch<Doc> compose(covariant ZorphyPatch<Doc> next) => this;
  @override
  ZorphyPatch<Doc> invert(Doc before) => const DocPatch(<String, Object?>{});
  @override
  Map<String, Object?> toWire() => changes;
  @override
  Set<String> get changedPaths => changes.keys.map((key) => '/$key').toSet();
}

/// Answers one canned 200 pull. [contentType] is sent verbatim so a test can
/// force `Response.body` to decode the UTF-8 bytes as a different charset;
/// with the resolved http version the no-charset default is already utf8, so
/// the discriminating case pins `charset=iso-8859-1` to force the
/// body-vs-bodyBytes divergence the #2187 fix removes.
final class Utf8PullClient extends http.BaseClient {
  Utf8PullClient(this.body, {this.contentType = 'application/json'});
  final String body;
  final String contentType;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(body)),
        200,
        headers: <String, String>{'content-type': contentType},
        request: request,
      );
  @override
  void close() {}
}

/// Records every authorization header (all casings) each request carries.
final class AuthRecordingClient extends http.BaseClient {
  AuthRecordingClient(this.envelope);
  final String envelope;
  final List<List<String>> authorizations = <List<String>>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    authorizations.add(
      request.headers.entries
          .where((entry) => entry.key.toLowerCase() == 'authorization')
          .map((entry) => entry.value)
          .toList(),
    );
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(envelope)),
      200,
      request: request,
    );
  }
  @override
  void close() {}
}

HttpJsonSyncTransport<Doc, String> _transport(
  http.Client client, {
  Map<String, String> headers = const <String, String>{},
  Future<String?> Function()? authorize,
}) =>
    HttpJsonSyncTransport<Doc, String>(
      Uri.parse('https://example.test'),
      '/items',
      client: client,
      headers: headers,
      authorize: authorize,
      encodeKey: (key) => key,
      encodePatch: (patch) => patch.toWire(),
      decodePatch: (json) => DocPatch(Map<String, Object?>.from(json as Map)),
    );

const String _emptyEnvelope = '{"cursor": null, "entries": []}';

void main() {
  test('a UTF-8 pull whose body would be charset-decoded wrong still decodes '
      'as UTF-8 from bodyBytes', () async {
    // UTF-8 bytes under a charset=iso-8859-1 label: the unfixed
    // `jsonDecode(response.body)` mojibakes them, the fixed
    // `jsonDecode(utf8.decode(response.bodyBytes))` returns the exact string.
    final transport = _transport(
      Utf8PullClient(
        '{"cursor": null, "entries": [{"key": "doc-1", '
        '"patch": {"id": "İstanbul €"}}]}',
        contentType: 'application/json; charset=iso-8859-1',
      ),
    );
    final result = await transport.remotePatches();
    expect(result.isOk, isTrue, reason: 'the pull succeeds');
    final patches =
        (result as Ok<ZfaSyncPull<Doc, String>, AppFailure>).value.patches;
    expect(patches.keys, <String>['doc-1']);
    final applied = patches['doc-1']!.apply(Doc(id: ''));
    expect(
      applied.id,
      'İstanbul €',
      reason: 'the body must be decoded as UTF-8 from bodyBytes, not '
          'charset-decoded from Response.body',
    );
  });

  test('negative control: a plain UTF-8 body without charset decodes intact',
      () async {
    final transport = _transport(
      Utf8PullClient('{"cursor": null, "entries": [{"key": "doc-1", '
          '"patch": {"id": "İstanbul €"}}]}'),
    );
    final result = await transport.remotePatches();
    expect(result.isOk, isTrue);
    final patches =
        (result as Ok<ZfaSyncPull<Doc, String>, AppFailure>).value.patches;
    expect(patches['doc-1']!.apply(Doc(id: '')).id, 'İstanbul €');
  });

  test('negative control: without authorize the static headers pass through',
      () async {
    final client = AuthRecordingClient(_emptyEnvelope);
    final transport = _transport(
      client,
      headers: const <String, String>{'Authorization': 'Bearer static'},
    );
    final result = await transport.remotePatches();
    expect(result.isOk, isTrue);
    expect(
      client.authorizations.single,
      <String>['Bearer static'],
      reason: 'no authorize callback means no injection, headers unchanged',
    );
  });

  test('negative control: an empty authorize result leaves headers untouched',
      () async {
    final client = AuthRecordingClient(_emptyEnvelope);
    final transport = _transport(
      client,
      headers: const <String, String>{'Authorization': 'Bearer static'},
      authorize: () async => null,
    );
    final result = await transport.remotePatches();
    expect(result.isOk, isTrue);
    expect(
      client.authorizations.single,
      <String>['Bearer static'],
      reason: 'a null token injects nothing and strips nothing',
    );
  });
}
''';

/// Pairing test for [SyncHttpJsonSupportEmitters] (AGENTS.md rule 11): the
/// extension holds the transport's private helpers, and the module must render
/// every one of them.
void main() {
  const factory = SyncFactory();

  test('the support methods are the transport private helpers', () {
    expect(
      factory.httpJsonSupportMethods().map((m) => m.name).toList(),
      <String>[
        '_headersFor',
        '_send',
        '_dispatch',
        '_rejectCleartextCredentials',
        '_carriesCredentials',
        '_statusFailure',
        '_retryAfter',
        '_parseHttpDate',
        '_keyFromWire',
        '_keyFailure',
        'close',
      ],
    );
  });

  test('every support method is rendered into the HTTP-JSON module', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    for (final method in factory.httpJsonSupportMethods()) {
      expect(body, contains('${method.name}('.trim()));
    }
  });

  /// The survivors the secondary mutation sweep filed for this part, each
  /// pinned by its exact emitted fragment.
  test(
    'the support methods pin their guards, header names and month table',
    () {
      final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());

      expect(
        body,
        contains(
          "response.headers['retry-after'] ?? "
          "response.headers['Retry-After'];",
        ),
      );
      expect(body, contains("'Oct': 10,"));
      expect(body, contains("'Nov': 11,"));
      expect(body, contains("'Dec': 12,"));
    },
  );

  test('the HTTP-JSON module preserves a legal leap second only at 23:59', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(
      body,
      contains(
        'final isLeapSecond = second == 60 && hour == 23 && minute == 59;',
      ),
    );
    expect(body, contains('final checkedSecond = isLeapSecond ? 59 : second;'));
    expect(
      body,
      contains('DateTime.utc(year, month, day, hour, minute, checkedSecond)'),
    );
    expect(body, contains('date.second != checkedSecond'));
    expect(
      body,
      contains(
        'return isLeapSecond ? date.add(const Duration(seconds: 1)) : date;',
      ),
    );
  });

  /// Issue #1159: a status is classified by what it means, so a permanent
  /// client error is never retried and a 403 is not read as an expired login.
  test('the status mapping separates auth, policy and permanent 4xx', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());

    // 401 alone is the authentication answer; 403 is authorization.
    expect(body, contains('if (status == 401) {'));
    expect(body, contains('return AppFailure.unauthenticated('));
    expect(body, contains('if (status == 403) {'));
    expect(body, contains('return AppFailure.policyDenied('));

    // 408 is the one retryable 4xx timeout; 429 is handled before it.
    expect(body, contains('if (status == 408) {'));
    expect(body, contains('return AppFailure.timeout('));

    // Every other 4xx is permanent: retrying cannot change the request.
    expect(body, contains('if (status >= 400 && status < 500) {'));
    expect(body, contains('return AppFailure.unexpected('));
    expect(body, contains("code: 'sync.transport.client',"));

    // Order is part of the contract: each special 4xx must be matched
    // before the generic branch, or it degrades to a permanent failure.
    final generic = body.indexOf('if (status >= 400 && status < 500) {');
    expect(generic, isNonNegative);
    for (final special in <String>[
      'if (status == 429) {',
      'if (status == 410) {',
      'if (status == 408) {',
    ]) {
      expect(
        body.indexOf(special),
        allOf(isNonNegative, lessThan(generic)),
        reason: '$special must be emitted before the generic 4xx branch',
      );
    }
  });

  // #2039: a 3xx must be mapped explicitly, before the final network fallback,
  // so a redirect is never retried as a transient network error.
  test('the status mapping turns a redirect into a non-retryable failure', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('if (status >= 300 && status < 400) {'));
    expect(body, contains('sync endpoint redirected'));
    expect(body, contains("code: 'sync.transport.redirect',"));

    final redirect = body.indexOf("code: 'sync.transport.redirect',");
    final network = body.indexOf('return AppFailure.network(');
    expect(redirect, isNonNegative);
    expect(
      redirect,
      lessThan(network),
      reason: 'the redirect mapping must precede the final network fallback',
    );
  });

  // #2039: the emitted _send must run onUnauthorized between the first 401
  // response and the retry attempt, so a caching token provider can drop the
  // expired token before authorize() is called again.
  test('the 401 retry runs onUnauthorized before re-authorizing', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    final callback = body.indexOf('_onUnauthorized?.call()');
    final firstAttempt = body.indexOf('attempt().timeout(_timeout)');
    final retry = body.indexOf('attempt().timeout(_timeout)', firstAttempt + 1);

    expect(
      callback,
      isNonNegative,
      reason: 'the emitted _send must call onUnauthorized on a 401',
    );
    expect(firstAttempt, isNonNegative);
    expect(retry, greaterThan(firstAttempt));
    expect(
      callback,
      greaterThan(firstAttempt),
      reason: 'onUnauthorized runs after the first 401 response',
    );
    expect(
      callback,
      lessThan(retry),
      reason: 'onUnauthorized runs before the retry authorize()',
    );
  });

  // #2715 defect 2: the unauthorized handler must run INSIDE the transport
  // timeout. A bare `await _onUnauthorized?.call();` between two
  // `attempt().timeout(_timeout)` calls lets a hanging token refresh outlive
  // the request budget, so the 401 retry is not bounded.
  test('the 401 unauthorized handler runs inside the request timeout', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(
      body,
      contains('_onUnauthorized?.call().timeout(_timeout)'),
      reason:
          'the emitted _send must bound the unauthorized handler by the '
          'request timeout; a bare `_onUnauthorized?.call();` runs OUTSIDE '
          'the timeout and unboundedly delays the retry',
    );
  });

  // #2039 bug reproduction, executed against the emitted transport: a 302/307
  // must be a non-retryable sync.transport.redirect, never AppFailure.network.
  test(
    'a 302/307 answers sync.transport.redirect, never a network failure',
    () async {
      final result = await _runEmittedSuite(
        'redirect_test.dart',
        _redirectSuite,
      );
      expect(
        result.exitCode,
        0,
        reason:
            'the emitted transport must map 302/307 to '
            'sync.transport.redirect\n${result.stdout}\n${result.stderr}',
      );
    },
  );

  // #2039 401 reproduction, executed: onUnauthorized fires exactly once
  // between the first 401 and the retry authorize() call.
  test(
    'onUnauthorized fires once between the 401 and the retry authorize',
    () async {
      final result = await _runEmittedSuite(
        'unauthorized_test.dart',
        _unauthorizedSuite,
      );
      expect(
        result.exitCode,
        0,
        reason:
            'onUnauthorized must run once before the retry authorize\n'
            '${result.stdout}\n${result.stderr}',
      );
    },
  );

  // #2129: _keyFromWire prefers the optional decodeKey hook; without it the
  // key must already be a K (the old `key is K ? key : null` behavior).
  test('_keyFromWire prefers the optional decodeKey hook', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('final decodeKey = _decodeKey'));
    expect(body, contains('if (decodeKey != null) return decodeKey(key);'));
    expect(body, contains('return key is K ? key : null;'));
  });

  // #2129 bug reproduction, executed against the emitted transport: a
  // non-primitive key round-trips when decodeKey is supplied; a decodeKey
  // that answers null or throws becomes a typed sync.pull.key failure (never
  // a raw throw); omitting decodeKey keeps the `key is K` behavior in both
  // directions (a String key still pulls, a Map key still fails).
  test('the emitted transport honours decodeKey and keeps the default key behavior', () async {
    final result = await _runEmittedSuite(
      'decode_key_test.dart',
      _decodeKeySuite,
    );
    expect(
      result.exitCode,
      0,
      reason:
          'the emitted transport must decode keys through decodeKey and '
          'preserve the default key is K behavior\n'
          '${result.stdout}\n${result.stderr}',
    );
  });

  // #2187 bug reproduction, executed against the emitted transport: a UTF-8
  // pull body without charset must decode intact (not latin1 mojibake), and a
  // static Authorization must be replaced case-insensitively by the fresh
  // bearer; the negative controls prove the unchanged paths.
  test(
    'the emitted transport decodes UTF-8 from bodyBytes and keeps controls',
    () async {
      final result = await _runEmittedSuite(
        'utf8_auth_test.dart',
        _utf8AuthSuite,
      );
      expect(
        result.exitCode,
        0,
        reason:
            'the emitted transport must decode a charset-mismatched UTF-8 body '
            'as UTF-8 from bodyBytes and leave the negative-control paths '
            'unchanged; the Authorization dedupe itself is fragment-pinned '
            '(http normalizes header case, so the map-level duplicate is not '
            'observable through the transport)\n'
            '${result.stdout}\n${result.stderr}',
      );
    },
  );
}
