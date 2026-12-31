import 'dart:io';

import 'package:test/test.dart';

import 'zuraffa_flutter_testing_support.dart';

/// The live backend: either VM Service URI form, main-isolate discovery,
/// `ext.zuraffa.*` calls and the `flutter run` launcher.
void main() {
  final vm = emitTesting()['lib/src/testing/zfa_vm_service_e2e_driver.dart']!;

  group('ZfaVmServiceE2eDriver', () {
    test('connects from the URI the tooling printed', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> connect('));
      expect(
        vm,
        contains(
          'final webSocketUri = zfaVmServiceWebSocketUri(vmServiceUri);',
        ),
      );
      expect(vm, contains('vmServiceConnectUri(webSocketUri.toString())'));
    });

    test('calls the ext.zuraffa prefix of every extension', () {
      expect(vm, contains("'ext.zuraffa.\$extension',"));
    });

    test('declares call extension as a required positional parameter', () {
      // Mutation survivor: builtin.list.clear_0 on the `required:` list of
      // the `call` method at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:310. Emptying the
      // list drops the `extension` positional parameter the body reads, yet
      // the body-only assertion above still passes. Pin the emitted
      // signature itself so the change cannot pass silently.
      expect(
        vm,
        contains('''
  @override
  Future<Map<String, Object?>> call(
    String extension, [
    Map<String, Object?> request = const <String, Object?>{},
  ]) async {'''),
      );
    });

    // A mutation survivor (issue #1637): the mutant `builtin.list.clear_0`
    // emptied the `call` method's optional parameter list and the suite still
    // passed — nothing asserted the request map the driver forwards to the
    // extension. Pin the optional signature so the mutant dies.
    test('call takes the optional request map with its empty default', () {
      expect(
        vm,
        contains(
          'Future<Map<String, Object?>> call(\n'
          '    String extension, [\n'
          '    Map<String, Object?> request = const <String, Object?>{},\n'
          '  ]) async {',
        ),
        reason: 'the call signature must accept the optional request map',
      );
    });

    // Issue 1445 finding 5: the RPCError retry must bind to the intended
    // isolate. Re-discovering and replaying onto whatever the inventory now
    // selects could land a mutating command on a different app instance after
    // a hot restart, with the caller never told the target changed.
    // Issue 1925: the RPCError guard must DISCOVER the isolate fresh. The old
    // code read the cache, so the guard was dead code and the replay landed on
    // a different app isolate after a hot restart.
    test('replays an RPCError only against the intended isolate, else reports unknown', () {
      expect(
        vm,
        contains('final discovered = await _discoverIsolate();'),
        reason:
            'the guard must discover fresh, not read the cache (issue 1925)',
      );
      expect(
        vm,
        isNot(contains('final discovered = await _isolate();')),
        reason: 'the cached _isolate() must not drive the RPCError guard',
      );
      expect(
        vm,
        contains('if (discovered != isolateId) {'),
        reason: 'a changed isolate must not be replayed onto',
      );
      expect(
        vm,
        contains('the command outcome is unknown'),
        reason: 'a changed isolate reports an unknown outcome requiring revalidation',
      );
      expect(
        vm,
        contains('must be revalidated before retrying'),
        reason: 'the caller is told to revalidate, not silently retried',
      );
      // Issue 2122: the stale cache is cleared BEFORE rediscovery, so a
      // throwing rediscovery cannot leave the old id cached; the replay is
      // still gated behind the same-isolate check (a changed isolate is not
      // replayed onto) and targets the discovered isolate directly.
      expect(
        vm.indexOf('_isolateId = null;'),
        lessThan(vm.indexOf('final discovered = await _discoverIsolate();')),
        reason: 'the stale cache is cleared before rediscovery (issue 2122)',
      );
      expect(
        vm.indexOf('if (discovered != isolateId) {'),
        lessThan(
          vm.indexOf('return _client.callExtension(\n        discovered,'),
        ),
        reason: 'the replay is gated behind the same-isolate check',
      );
      expect(
        vm,
        contains('return _client.callExtension(\n        discovered,'),
        reason: 'the retry replays against the discovered isolate',
      );
      expect(
        vm,
        isNot(
          contains('return _client.callExtension(\n        await _isolate(),'),
        ),
        reason: 'the retry must not re-discover via _isolate() (issue 1925)',
      );
    });

    test(
      'caches the main isolate and refuses a VM with no Flutter isolate',
      () {
        // Issue 1925: discovery moved into _discoverIsolate (always queries
        // the VM); _isolate only caches. Mutation survivor #1639: the flipped
        // null guard must still die.
        expect(
          vm,
          contains('Future<String> _discoverIsolate() async {'),
          reason: 'the fresh discovery is its own method (issue 1925)',
        );
        expect(
          vm,
          contains(r'''
    final cached = _isolateId;
    if (cached != null) return cached;
    return _isolateId = await _discoverIsolate();'''),
          reason: '_isolate caches and delegates discovery to _discoverIsolate',
        );
        expect(
          vm,
          contains(r'''
    final isolates = await _client.isolates();
    final selected = selectMainFlutterIsolate(isolates);
    if (selected == null) {
      throw ZfaE2eUnavailable(
        'discoverMainFlutterIsolate',
        'the VM reports no Flutter isolate ($isolates): start the app in '
            'debug mode so its main isolate registers ext.zuraffa.* or '
            'ext.flutter.*',
      );
    }
    return selected;'''),
          reason: '_discoverIsolate discovers fresh and throws when none',
        );
        expect(vm, isNot(contains('return _isolateId = selected;')));
        expect(vm, isNot(contains('if (selected != null) {')));
      },
    );

    // A mutation survivor (issue #1641): the mutant `builtin.arith.mul_0`
    // rewrote `ext.flutter.*` to `ext.flutter./` in the emitted no-isolate
    // diagnostic and the suite still passed — nothing asserted what the
    // thrown message tells the operator to register. Pin the prefix it names.
    test('the no-isolate diagnostic names the ext.flutter prefix', () {
      expect(vm, contains('the VM reports no Flutter isolate'));
      expect(
        vm,
        contains(
          "'debug mode so its main isolate registers ext.zuraffa.* or '",
        ),
        reason: 'the diagnostic names the ext.zuraffa prefix to register',
      );
      expect(
        vm,
        contains("'ext.flutter.*',"),
        reason: 'the diagnostic names the ext.flutter prefix to register',
      );
    });

    test('launches flutter run and owns the process', () {
      expect(vm, contains('static Future<ZfaVmServiceE2eDriver> launch('));
      expect(vm, contains("'run',"));
      expect(vm, contains("'-d',"));
      expect(vm, contains('await uri.future.timeout(timeout);'));
      expect(vm, contains('process.kill();'));
    });
  });

  group('URI normalization', () {
    test('maps http to ws and completes the path', () {
      expect(vm, contains('Uri zfaVmServiceWebSocketUri(Uri uri)'));
      expect(vm, contains("case 'http':"));
      expect(vm, contains("case 'https':"));
      expect(vm, contains("path.endsWith('/ws')"));
      expect(vm, contains(r"'${path.endsWith('/') ? path : '$path/'}ws'"));
    });

    test('parses the flutter run banner', () {
      expect(
        vm,
        contains('Uri? zfaVmServiceUriFromFlutterRunOutput(String line)'),
      );
      expect(vm, contains("r'A Dart VM Service .* is available at: (\\S+)'"));
    });

    test('carries the flutter run banner docs', () {
      // The doc line is emitted verbatim on the helper. Emptying the `docs:`
      // list leaves the signature and regex body assertions above intact, so
      // pin the docs themselves to kill that mutant (builtin.list.clear_0 on
      // the `docs:` list of `_flutterRunUriFunction`, issue #1642).
      expect(
        vm,
        contains(
          '/// The VM service URI in one `flutter run` output line, or `null`.',
        ),
      );
    });

    test('returns null only when the flutter run banner is absent', () {
      // Mutation survivor: builtin.op.eq_0 flips the match guard in
      // zfaVmServiceUriFromFlutterRunOutput at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:433
      // (`match == null` -> `match != null`), so a real banner returns null
      // and a banner-less line dereferences a null match. The old substring
      // assertions matched both shapes. Pin the emitted return and forbid the
      // inverted form (issue #1643).
      expect(
        vm,
        contains(
          'return match == null ? null : Uri.tryParse(match.group(1)!);',
        ),
      );
      expect(
        vm,
        isNot(
          contains(
            'return match != null ? null : Uri.tryParse(match.group(1)!);',
          ),
        ),
      );
    });
  });

  group('main isolate discovery', () {
    test('prefers ext.zuraffa, then main, then ext.flutter (issue 2112)', () {
      expect(
        vm,
        contains(
          'String? selectMainFlutterIsolate(Iterable<ZfaVmIsolate> isolates)',
        ),
      );
      // Issue 2112: the selection order is ext.zuraffa.* first, then a
      // main-named isolate, then ext.flutter.*, then the first non-service
      // isolate. Pin the order by index and forbid the old main-first and
      // combined-prefix shapes so a flip cannot pass silently.
      final extZuraffa = vm.indexOf("name.startsWith('ext.zuraffa.')");
      final main = vm.indexOf("if (isolate.name == 'main') return isolate.id;");
      final extFlutter = vm.indexOf("name.startsWith('ext.flutter.')");
      expect(
        extZuraffa,
        greaterThan(-1),
        reason: 'the ext.zuraffa pass exists',
      );
      expect(main, greaterThan(-1), reason: 'the main-name pass exists');
      expect(
        extFlutter,
        greaterThan(-1),
        reason: 'the ext.flutter pass exists',
      );
      expect(
        extZuraffa,
        lessThan(main),
        reason: 'ext.zuraffa.* is selected before a main-named isolate',
      );
      expect(
        main,
        lessThan(extFlutter),
        reason: 'a main-named isolate is selected before ext.flutter.*',
      );
      expect(
        vm,
        isNot(contains("const <String>['ext.zuraffa.', 'ext.flutter.']")),
        reason: 'the old combined prefix loop must be gone (issue 2112)',
      );
      expect(
        vm,
        contains(
          '/// one registering `ext.zuraffa.*`, then a `main`-named isolate, then',
        ),
        reason: 'the doc comment names the new selection order',
      );
    });

    test('skips the runtime service isolates', () {
      expect(vm, contains("'vm-service',"));
      expect(vm, contains("'kernel-worker',"));
    });

    test('names the ext.zuraffa and ext.flutter extensions when none is found', () {
      expect(
        vm,
        contains(
          "'the VM reports no Flutter isolate (\$isolates): start the app in '",
        ),
      );
      expect(
        vm,
        contains(
          "'debug mode so its main isolate registers ext.zuraffa.* or '",
        ),
      );
      expect(vm, contains("'ext.flutter.*',"));
    });

    test('selects an isolate that registers a matching extension prefix', () {
      // Mutation survivor: builtin.if_0 at
      // lib/src/self_host/zuraffa_flutter_testing_vm.dart:442 (now 456).
      // Issue 2112: the prefix is inlined per pass (ext.zuraffa.*, then a
      // main-named isolate, then ext.flutter.*). Negating a guard selects the
      // first isolate that does NOT register the prefix. Pin each exact guard
      // and forbid its negation so the flip cannot survive (issue #1644).
      expect(
        vm,
        contains(
          "if (isolate.extensionRPCs.any((name) => name.startsWith('ext.zuraffa.'))) {",
        ),
        reason: 'the ext.zuraffa guard must be positive',
      );
      expect(
        vm,
        isNot(
          contains(
            "if (!(isolate.extensionRPCs.any((name) => name.startsWith('ext.zuraffa.')))) {",
          ),
        ),
        reason: 'the ext.zuraffa guard must not be negated (issue #1644)',
      );
      expect(
        vm,
        contains(
          "if (isolate.extensionRPCs.any((name) => name.startsWith('ext.flutter.'))) {",
        ),
        reason: 'the ext.flutter guard must be positive',
      );
      expect(
        vm,
        isNot(
          contains(
            "if (!(isolate.extensionRPCs.any((name) => name.startsWith('ext.flutter.')))) {",
          ),
        ),
        reason: 'the ext.flutter guard must not be negated (issue #1644)',
      );
    });
  });

  // Issue 1854: every request-bearing emitted `ext.zuraffa.*` handler reads
  // the request as the single JSON-string `parameters['request']` entry
  // (`parameters['request'] ?? '{}'`, xray_wire_helpers.dart `_answer`), while
  // `LiveVmServiceClient.callExtension` sent the args map raw. A raw call
  // reaches the handler as `{}` and fails `xray.request.field`. Pin both the
  // emitted wire shape and a live `store.seed` / `ui.query` round trip.
  group(
    'request envelope: driver produces, LiveVmServiceClient passes through',
    () {
      test('the driver envelopes the request before callExtension (happy path and retry)', () {
        expect(
          vm,
          contains("<String, String>{'request': jsonEncode(request)},"),
          reason: 'the withClient driver must wrap the request as the envelope',
        );
        const envelope = "<String, String>{'request': jsonEncode(request)},";
        expect(
          vm.split(envelope).length - 1,
          2,
          reason:
              'both the happy path and the RPCError retry pass the envelope',
        );
        expect(
          vm,
          isNot(
            contains("'ext.zuraffa.\$extension',\n        request,\n      )"),
          ),
          reason: 'the driver must not pass the raw request map',
        );
      });

      test('LiveVmServiceClient validates the envelope and passes it through (no re-wrap)', () {
        expect(
          vm,
          contains("final payload = args['request'];"),
          reason:
              'the live client reads the envelope into a local (issue 1925)',
        );
        expect(
          vm,
          contains('if (payload is! String) {'),
          reason:
              'a non-string envelope must throw, not TypeError (issue 1925)',
        );
        expect(
          vm,
          contains('expected JSON-string args["request"] for '),
          reason: 'the diagnostic names the JSON-string request contract',
        );
        expect(
          vm,
          contains("args: <String, String>{'request': payload},"),
          reason: 'the validated payload is passed through (no re-wrap)',
        );
        expect(
          vm,
          isNot(
            contains("args: <String, String>{'request': jsonEncode(args)},"),
          ),
          reason: 'LiveVmServiceClient must not re-wrap an envelope (double envelope)',
        );
        expect(
          vm,
          isNot(
            contains(
              "args: <String, String>{'request': args['request'] as String},",
            ),
          ),
          reason: 'the unsafe cast is gone (issue 1925)',
        );
      });

      test('a live ext.zuraffa.* round trip carries one envelope', () async {
        final classes = <String>[
          _extractClass(vm, 'final class ZfaVmIsolate'),
          _extractClass(vm, 'abstract interface class ZfaVmServiceClient'),
          _extractClass(vm, 'final class LiveVmServiceClient'),
          // Issue 1925: the live client now throws ZfaE2eUnavailable on a
          // malformed envelope, so the probe needs that real class too.
          _extractClass(
            File('testing_emit_fixtures/zfa_e2e_driver_errors.dart')
                .readAsStringSync(),
            'final class ZfaE2eUnavailable',
          ),
        ].join('\n\n');
        final workspace = await Directory.systemTemp.createTemp(
          'zcg_vm_request_',
        );
        addTearDown(() {
          if (workspace.existsSync()) workspace.deleteSync(recursive: true);
        });
        final probe = File('${workspace.path}/vm_request_probe.dart')
          ..writeAsStringSync('''
import 'dart:convert';

import 'package:vm_service/vm_service.dart' as vm;

$classes

/// Answers like the emitted ext.zuraffa.* handlers: the request object is the
/// JSON string in `parameters['request'] ?? '{}'`.
final class _FakeVmService extends vm.VmService {
  _FakeVmService() : super(const Stream<Object?>.empty(), (String _) {});

  final List<Map<String, Object?>> calls = <Map<String, Object?>>[];

  @override
  Future<vm.Response> callServiceExtension(
    String method, {
    String? isolateId,
    Map<String, dynamic>? args,
  }) async {
    calls.add(<String, Object?>{
      'method': method,
      'isolateId': isolateId,
      'args': args == null ? null : Map<String, Object?>.from(args),
    });
    final requestJson = args == null ? null : args['request'];
    final Map<String, Object?> request;
    if (requestJson is String) {
      final decoded = jsonDecode(requestJson);
      request = decoded is Map
          ? Map<String, Object?>.from(decoded)
          : const <String, Object?>{};
    } else {
      request = const <String, Object?>{};
    }
    final response = vm.Response();
    response.json = _dispatch(method, request);
    return response;
  }

  Map<String, Object?> _dispatch(
    String method,
    Map<String, Object?> request,
  ) {
    switch (method) {
      case 'ext.zuraffa.store.seed':
        final store = request['store'];
        if (store is! String || store.trim().isEmpty) {
          return const <String, Object?>{
            'failure': <String, Object?>{
              'message': 'The X-Ray request needs a string "store"',
              'code': 'xray.request.field',
            },
          };
        }
        final records = request['records'];
        return <String, Object?>{
          'store': store,
          'seeded': records is List ? records.length : 0,
        };
      case 'ext.zuraffa.ui.query':
        final contractId = request['contractId'];
        if (contractId is! String || contractId.trim().isEmpty) {
          return const <String, Object?>{
            'failure': <String, Object?>{
              'message': 'The UI query needs a "contractId" or a "predicate"',
              'code': 'xray.ui.query',
            },
          };
        }
        return <String, Object?>{
          'contractId': contractId,
          'matches': <Object?>[],
        };
      case 'ext.zuraffa.describe':
        return const <String, Object?>{'route': '/'};
      default:
        return <String, Object?>{
          'failure': <String, Object?>{'code': 'xray.unknown', 'method': method},
        };
    }
  }
}

void main() async {
  void check(bool actual, String label) {
    if (!actual) throw StateError('failed: \$label');
  }

  final service = _FakeVmService();
  final client = LiveVmServiceClient(service);

  final seeded = await client.callExtension(
    'isolates/1',
    'ext.zuraffa.store.seed',
    <String, String>{
      'request': jsonEncode({'store': 'Listing', 'records': <Object?>[]}),
    },
  );
  check(
    seeded['store'] == 'Listing' && seeded['seeded'] == 0,
    'store.seed round-trips through parameters[request]: \$seeded',
  );

  final queried = await client.callExtension(
    'isolates/1',
    'ext.zuraffa.ui.query',
    <String, String>{
      'request': jsonEncode({'contractId': 'zfa.zikzak.listing.grid.root'}),
    },
  );
  check(
    queried['contractId'] == 'zfa.zikzak.listing.grid.root' &&
        !queried.containsKey('failure'),
    'ui.query round-trips through parameters[request]: \$queried',
  );

  final described = await client.callExtension(
    'isolates/1',
    'ext.zuraffa.describe',
    <String, String>{'request': jsonEncode(const <String, Object?>{})},
  );
  check(
    described['route'] == '/',
    'describe ignores the request parameter: \$described',
  );

  final args = service.calls.first['args'];
  check(args is Map, 'the VM service receives a parameter map: \$args');
  final parameters = args! as Map<Object?, Object?>;
  check(
    parameters.length == 1 && parameters['request'] is String,
    'the request is the single JSON-string parameters[request]: \$parameters',
  );
  final seedDecoded =
      jsonDecode(parameters['request']! as String) as Map<Object?, Object?>;
  check(
    seedDecoded['store'] == 'Listing' && seedDecoded['records'] is List,
    'the structured args survive jsonEncode: \$seedDecoded',
  );

  print('ok');
}
''');
        final run = await Process.run(Platform.resolvedExecutable, <String>[
          '--packages=${Directory.current.absolute.path}/.dart_tool/'
              'package_config.json',
          probe.path,
        ]);
        expect(
          run.exitCode,
          0,
          reason:
              'the emitted LiveVmServiceClient broke the ext.zuraffa.* request '
              'contract:\nSTDOUT:${run.stdout}\nSTDERR:${run.stderr}',
        );
        expect(run.stdout, contains('ok'));
      });
    },
  );

  // Issue 1925: the hot-restart guard must DISCOVER the isolate fresh. The
  // old code read the cache, so the guard was dead and the replay landed on
  // a different app isolate after a hot restart.
  group('hot restart discards the cached isolate issue 1925', () {
    test(
      'a changed main isolate after RPCError throws and is not replayed',
      () async {
        await _expectProbeOk(
          _buildDriverProbe(
            vm: vm,
            errorsFixture: _errorsFixtureSource(),
            scenario: _hotRestartScenario,
          ),
          reason: 'a hot restart must throw ZfaE2eUnavailable and not replay',
        );
      },
    );
  });

  group(
    'same-isolate RPCError retries once and keeps the cache issue 1925',
    () {
      test(
        'retries once against the same isolate and does not clear the cache',
        () async {
          await _expectProbeOk(
            _buildDriverProbe(
              vm: vm,
              errorsFixture: _errorsFixtureSource(),
              scenario: _transientScenario,
            ),
            reason: 'a same-isolate retry must succeed once and keep the cache',
          );
        },
      );
    },
  );

  group('stale isolate cache survives a failed rediscovery issue 2122', () {
    test('a failed rediscovery clears the cache, so the next call re-discovers '
        'and succeeds', () async {
      await _expectProbeOk(
        _buildDriverProbe(
          vm: vm,
          errorsFixture: _errorsFixtureSource(),
          scenario: _staleCacheScenario,
        ),
        reason:
            'a failed rediscovery must not leave the stale isolate id '
            'cached; the next call must re-discover and succeed',
      );
    });
  });

  // Issue 2112: an RPCError must never replay a mutating extension — a
  // replayed store.seed/dispatch/ui.act/navigate would double-apply state.
  // Only the idempotent read-only extensions may replay on the same isolate.
  group('issue 2112 mutating RPCs are never replayed after RPCError', () {
    test('a mutating extension throws ZfaE2eUnavailable without replaying', () async {
      // Issue 2112: pin the exact allowlist and the rethrow so the guard
      // cannot be emptied or reworded into a replay while the probe stays green.
      expect(
        vm,
        contains(
          'if (!const {\n'
          "        'describe',\n"
          "        'tree',\n"
          "        'query',\n"
          "        'ui.query',\n"
          '      }.contains(extension)) {',
        ),
        reason:
            'the read-only allowlist is exactly the four idempotent '
            'names (issue 2112)',
      );
      expect(
        vm,
        contains('is not idempotent; after an RPCError on the same '),
        reason: 'the mutating rethrow states the outcome is unknown',
      );
      await _expectProbeOk(
        _buildDriverProbe(
          vm: vm,
          errorsFixture: _errorsFixtureSource(),
          scenario: _mutatingRpcScenario,
        ),
        reason:
            'a mutating extension must throw ZfaE2eUnavailable and not replay',
      );
    });
  });

  // Issue 2112 boundary: the allowlisted read-only extensions still replay
  // once on the same isolate and keep the cache — the fix must not over-block
  // them. (This scenario passes on the unfixed tree too: it pins the
  // allowlist, not the bug.)
  group('issue 2112 read-only RPCs still replay once', () {
    test(
      'describe/tree/query/ui.query replay once and keep the cache',
      () async {
        await _expectProbeOk(
          _buildDriverProbe(
            vm: vm,
            errorsFixture: _errorsFixtureSource(),
            scenario: _readOnlyRpcScenario,
          ),
          reason:
              'read-only extensions must still replay once and keep the cache',
        );
      },
    );
  });

  // Issue 2112: selectMainFlutterIsolate prefers ext.zuraffa.* over a
  // main-named isolate lacking it, then main over ext.flutter, then the
  // first non-service isolate.
  group('issue 2112 selectMainFlutterIsolate prefers ext.zuraffa', () {
    test(
      'an ext.zuraffa isolate beats a main-named isolate lacking it',
      () async {
        await _expectProbeOk(
          _buildDriverProbe(
            vm: vm,
            errorsFixture: _errorsFixtureSource(),
            scenario: _selectOrderScenario,
          ),
          reason: 'selectMainFlutterIsolate must prefer ext.zuraffa over main',
        );
      },
    );
  });

  group('LiveVmServiceClient cast guard issue 1925', () {
    test('missing or non-string args[request] throws ZfaE2eUnavailable, not TypeError', () async {
      await _expectProbeOk(
        _buildLeafProbe(
          vm: vm,
          errorsFixture: _errorsFixtureSource(),
          scenario: _liveClientScenario,
        ),
        reason: 'LiveVmServiceClient must reject a non-string envelope',
      );
    });
  });
}

/// Cuts one emitted class declaration out of emitted source, from [header] to
/// the brace that closes it.
String _extractClass(String source, String header) {
  final start = source.indexOf(header);
  expect(start, isNot(-1), reason: 'emitted source declares no $header');
  var depth = 0;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $header');
}

/// Cuts one top-level declaration (class or function) out of [source], from
/// [header] to the brace that closes it.
String _extractByHeader(String source, String header) {
  final start = source.indexOf(header);
  expect(start, isNot(-1), reason: 'source declares no $header');
  var depth = 0;
  var began = false;
  for (var index = start; index < source.length; index++) {
    final char = source[index];
    if (char == '{') {
      depth++;
      began = true;
    } else if (char == '}') {
      depth--;
      if (began && depth == 0) {
        return source.substring(start, index + 1);
      }
    }
  }
  fail('unbalanced braces in $header');
}

/// The errors facet, for the real [ZfaE2eUnavailable] the driver throws.
String _errorsFixtureSource() =>
    File('testing_emit_fixtures/zfa_e2e_driver_errors.dart').readAsStringSync();

/// Runs [probeSource] in a temp file against the repo's package config and
/// asserts it exits 0 printing ok, with [reason] on failure.
Future<void> _expectProbeOk(
  String probeSource, {
  required String reason,
}) async {
  final workspace = await Directory.systemTemp.createTemp('zcg_1925_');
  addTearDown(() {
    if (workspace.existsSync()) workspace.deleteSync(recursive: true);
  });
  final probe = File('${workspace.path}/probe.dart')
    ..writeAsStringSync(probeSource);
  final run = await Process.run(Platform.resolvedExecutable, <String>[
    '--packages=${Directory.current.absolute.path}/.dart_tool/package_config.json',
    probe.path,
  ]);
  expect(
    run.exitCode,
    0,
    reason: '$reason\nSTDOUT:${run.stdout}\nSTDERR:${run.stderr}',
  );
  expect(run.stdout, contains('ok'));
}

const String _imports = '''
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:vm_service/vm_service_io.dart' as vm_io;
''';

/// Assembles a runnable probe: imports, an optional channel-base stub, the
/// extracted emitted pieces, and [scenario] as the probe's body.
String _assembleProbe(
  List<String> pieces,
  String scenario, {
  String stubBase = '',
}) {
  return '$_imports\n$stubBase\n\n${pieces.join('\n\n')}\n\n$scenario';
}

/// A probe over the emitted driver: the generated pieces minus the flutter
/// import and the `@visibleForTesting` test-seam annotation (neither is
/// logic), over a stub channel base and the real ZfaE2eUnavailable.
String _buildDriverProbe({
  required String vm,
  required String errorsFixture,
  required String scenario,
}) {
  final pieces = <String>[
    _extractByHeader(vm, 'final class ZfaVmIsolate'),
    _extractByHeader(vm, 'abstract interface class ZfaVmServiceClient'),
    _extractByHeader(vm, 'final class LiveVmServiceClient'),
    _extractByHeader(
      vm,
      'final class ZfaVmServiceE2eDriver',
    ).replaceAll('@visibleForTesting\n', ''),
    _extractByHeader(
      vm,
      'String? selectMainFlutterIsolate(Iterable<ZfaVmIsolate> isolates)',
    ),
    _extractByHeader(vm, 'Uri zfaVmServiceWebSocketUri(Uri uri)'),
    _extractByHeader(
      vm,
      'Uri? zfaVmServiceUriFromFlutterRunOutput(String line)',
    ),
    _extractByHeader(errorsFixture, 'final class ZfaE2eUnavailable'),
  ];
  const stubBase = '''
/// Stub of the channel base: the driver overrides [call] and [close] and
/// touches no other base member, so the stub carries those two.
abstract class ZfaE2eChannelDriver {
  Future<Map<String, Object?>> call(
    String extension, [
    Map<String, Object?> request = const <String, Object?>{},
  ]);
  Future<void> close();
}
''';
  return _assembleProbe(pieces, scenario, stubBase: stubBase);
}

/// A probe over the emitted leaf classes plus the real exception (no base
/// facade, no flutter).
String _buildLeafProbe({
  required String vm,
  required String errorsFixture,
  required String scenario,
}) {
  final pieces = <String>[
    _extractByHeader(vm, 'final class ZfaVmIsolate'),
    _extractByHeader(vm, 'abstract interface class ZfaVmServiceClient'),
    _extractByHeader(vm, 'final class LiveVmServiceClient'),
    _extractByHeader(errorsFixture, 'final class ZfaE2eUnavailable'),
  ];
  return _assembleProbe(pieces, scenario);
}

// Issue 1925 hot restart: the first RPCError lands on isolates/1, the VM then
// reports a DIFFERENT main isolate; the retry must throw and not replay.
const String _hotRestartScenario = r'''
class _ScriptedClient implements ZfaVmServiceClient {
  _ScriptedClient(this._script);
  final List<List<ZfaVmIsolate>> _script;
  int isolatesCalls = 0;
  final List<String> callTargets = <String>[];

  @override
  Future<List<ZfaVmIsolate>> isolates() async {
    final index = isolatesCalls < _script.length ? isolatesCalls : _script.length - 1;
    isolatesCalls++;
    return _script[index];
  }

  @override
  Future<Map<String, Object?>> callExtension(
    String isolateId,
    String method,
    Map<String, Object?> args,
  ) async {
    callTargets.add(isolateId);
    if (callTargets.length == 1) {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'the app restarted');
    }
    return <String, Object?>{'ok': true};
  }

  @override
  Future<void> close() async {}
}

Future<void> main() async {
  final client = _ScriptedClient(<List<ZfaVmIsolate>>[
    <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/1', name: 'main')],
    <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/2', name: 'main')],
  ]);
  final driver = ZfaVmServiceE2eDriver.withClient(client);
  String? message;
  try {
    await driver.call('describe');
  } on ZfaE2eUnavailable catch (error) {
    message = error.fixHint;
  }
  if (message == null) {
    stderr.writeln('FAIL: expected ZfaE2eUnavailable after a hot restart, '
        'but the command replayed and returned normally');
    exit(1);
  }
  if (client.callTargets.length != 1 ||
      client.callTargets.single != 'isolates/1') {
    stderr.writeln('FAIL: callExtension was replayed onto ${client.callTargets}');
    exit(1);
  }
  if (!message.contains('isolates/1 -> isolates/2')) {
    stderr.writeln('FAIL: unexpected message: $message');
    exit(1);
  }
  print('ok');
}
''';

// Issue 1925 transient: the VM keeps reporting the SAME main isolate, so the
// retry must succeed once against it and must NOT clear the cache (a later
// call must not re-discover).
const String _transientScenario = r'''
class _StableClient implements ZfaVmServiceClient {
  int isolatesCalls = 0;
  int callAttempts = 0;
  final List<String> callTargets = <String>[];

  @override
  Future<List<ZfaVmIsolate>> isolates() async {
    isolatesCalls++;
    return <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/1', name: 'main')];
  }

  @override
  Future<Map<String, Object?>> callExtension(
    String isolateId,
    String method,
    Map<String, Object?> args,
  ) async {
    callAttempts++;
    callTargets.add(isolateId);
    if (callAttempts == 1) {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'transient');
    }
    return <String, Object?>{'ok': true};
  }

  @override
  Future<void> close() async {}
}

Future<void> main() async {
  final client = _StableClient();
  final driver = ZfaVmServiceE2eDriver.withClient(client);
  final first = await driver.call('describe');
  if (first['ok'] != true) {
    stderr.writeln('FAIL: first call did not succeed after retry: $first');
    exit(1);
  }
  if (client.callTargets.length != 2 ||
      client.callTargets.any((t) => t != 'isolates/1')) {
    stderr.writeln('FAIL: expected exactly one retry against isolates/1, '
        'got ${client.callTargets}');
    exit(1);
  }
  final isolatesAfterFirst = client.isolatesCalls;
  final second = await driver.call('describe');
  if (second['ok'] != true) {
    stderr.writeln('FAIL: second call did not succeed: $second');
    exit(1);
  }
  if (client.isolatesCalls != isolatesAfterFirst) {
    stderr.writeln('FAIL: a same-isolate retry cleared the cache and '
        're-discovered (isolates() calls ${client.isolatesCalls}, '
        'expected $isolatesAfterFirst)');
    exit(1);
  }
  if (client.callTargets.length != 3 ||
      client.callTargets.any((t) => t != 'isolates/1')) {
    stderr.writeln('FAIL: second call did not hit isolates/1: '
        '${client.callTargets}');
    exit(1);
  }
  print('ok');
}
''';

// Issue 2122: a failed rediscovery (hot restart, no app isolate) must
// clear the stale cached isolate id before the throw, so the next call
// re-discovers and succeeds on the fresh isolate instead of reusing the dead
// one. Script: [isolates/1] (initial) -> [] (rediscovery finds no app
// isolate, throws) -> [isolates/2] (the app returned). Calls against the
// stale isolates/1 fail; only isolates/2 answers.
const String _staleCacheScenario = r'''
class _StaleCacheClient implements ZfaVmServiceClient {
  final List<List<ZfaVmIsolate>> _script;
  int isolatesCalls = 0;
  final List<String> callTargets = <String>[];

  _StaleCacheClient(this._script);

  @override
  Future<List<ZfaVmIsolate>> isolates() async {
    final index =
        isolatesCalls < _script.length ? isolatesCalls : _script.length - 1;
    isolatesCalls++;
    return _script[index];
  }

  @override
  Future<Map<String, Object?>> callExtension(
    String isolateId,
    String method,
    Map<String, Object?> args,
  ) async {
    callTargets.add(isolateId);
    if (callTargets.length == 1) {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'transient');
    }
    // The stale isolate is gone; only the fresh isolate answers.
    if (isolateId == 'isolates/1') {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'the stale isolate is gone');
    }
    return <String, Object?>{'ok': true};
  }

  @override
  Future<void> close() async {}
}

Future<void> main() async {
  final client = _StaleCacheClient(<List<ZfaVmIsolate>>[
    <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/1', name: 'main')],
    <ZfaVmIsolate>[],
    <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/2', name: 'main')],
  ]);
  final driver = ZfaVmServiceE2eDriver.withClient(client);

  // First call: RPCError, then rediscovery finds no app isolate (hot restart)
  // and throws. On the unfixed emitter the stale isolate id stays cached.
  String? firstError;
  try {
    await driver.call('describe');
  } on ZfaE2eUnavailable catch (error) {
    firstError = error.fixHint;
  }
  if (firstError == null) {
    stderr.writeln('FAIL: expected the first call to fail during the '
        'no-app-isolate window, but it succeeded');
    exit(1);
  }

  // Second call: the app is back with a fresh isolate. The fixed emitter
  // re-discovered (the cache was cleared) and succeeds on isolates/2; the
  // buggy emitter reuses the stale isolates/1 and fails again.
  try {
    final second = await driver.call('describe');
    if (second['ok'] != true) {
      stderr.writeln('FAIL: second call did not succeed after the app '
          'returned: $second');
      exit(1);
    }
    if (client.callTargets.last != 'isolates/2') {
      stderr.writeln('FAIL: the second call did not run against the fresh '
          'isolates/2, ran against ${client.callTargets.last}');
      exit(1);
    }
  } on ZfaE2eUnavailable catch (error) {
    stderr.writeln('FAIL: second call threw ZfaE2eUnavailable after the app '
        'returned — the stale cached isolate survived the failed '
        'rediscovery: ${error.fixHint}');
    exit(1);
  }
  print('ok');
}
''';

// Issue 1925 cast guard: a missing or non-string args['request'] must throw
// ZfaE2eUnavailable, never a raw TypeError, and must not reach the service.
const String _liveClientScenario = r'''
class _FakeVmService extends vm.VmService {
  _FakeVmService() : super(const Stream<Object?>.empty(), (String _) {});

  final List<Map<String, Object?>> calls = <Map<String, Object?>>[];

  @override
  Future<vm.Response> callServiceExtension(
    String method, {
    String? isolateId,
    Map<String, dynamic>? args,
  }) async {
    calls.add(<String, Object?>{
      'method': method,
      'isolateId': isolateId,
      'args': args == null ? null : Map<String, Object?>.from(args),
    });
    final response = vm.Response();
    response.json = <String, Object?>{'ok': true};
    return response;
  }
}

Future<void> main() async {
  final service = _FakeVmService();
  final client = LiveVmServiceClient(service);

  Future<void> attempt(Map<String, Object?> args, String label) async {
    try {
      await client.callExtension('isolates/1', 'ext.zuraffa.describe', args);
      stderr.writeln('FAIL: $label did not throw');
      exit(1);
    } on ZfaE2eUnavailable {
      // expected: a structured unavailable, not a TypeError
    } on TypeError {
      stderr.writeln('FAIL: $label threw TypeError instead of ZfaE2eUnavailable');
      exit(1);
    } on Object catch (error) {
      stderr.writeln('FAIL: $label threw ${error.runtimeType}: $error');
      exit(1);
    }
  }

  await attempt(<String, Object?>{}, 'missing args[request]');
  await attempt(<String, Object?>{'request': 42}, 'non-string args[request]');
  if (service.calls.isNotEmpty) {
    stderr.writeln('FAIL: the service was called despite a bad envelope: '
        '${service.calls}');
    exit(1);
  }
  print('ok');
}
''';

// Issue 2112: every mutating extension throws ZfaE2eUnavailable after a
// single RPCError and the client sees exactly one attempt — no replay. On the
// unfixed tree the replay returns {'ok': true} and this probe fails.
const String _mutatingRpcScenario = r'''
class _ScriptedClient implements ZfaVmServiceClient {
  int callAttempts = 0;
  final List<String> callTargets = <String>[];

  @override
  Future<List<ZfaVmIsolate>> isolates() async {
    return <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/1', name: 'main')];
  }

  @override
  Future<Map<String, Object?>> callExtension(
    String isolateId,
    String method,
    Map<String, Object?> args,
  ) async {
    callAttempts++;
    callTargets.add(isolateId);
    if (callAttempts == 1) {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'transient');
    }
    return <String, Object?>{'ok': true};
  }

  @override
  Future<void> close() async {}
}

Future<void> main() async {
  final mutating = <String>[
    'store.seed',
    'dispatch',
    'ui.act',
    'navigate',
    'task.waitIdle',
    'some.unknown.extension',
  ];
  for (final extension in mutating) {
    final client = _ScriptedClient();
    final driver = ZfaVmServiceE2eDriver.withClient(client);
    String? message;
    try {
      await driver.call(extension);
    } on ZfaE2eUnavailable catch (error) {
      message = error.fixHint;
    }
    if (message == null) {
      stderr.writeln('FAIL: $extension replayed after an RPCError and '
          'returned normally; the outcome is not unknown');
      exit(1);
    }
    if (client.callTargets.length != 1 ||
        client.callTargets.any((t) => t != 'isolates/1')) {
      stderr.writeln('FAIL: $extension replayed (${client.callTargets}); '
          'a mutating RPC must be attempted exactly once');
      exit(1);
    }
  }
  print('ok');
}
''';

// Issue 2112: the allowlisted read-only extensions still replay once on the
// same isolate and keep the cache — the fix must not over-block them. The
// unfixed tree passes this too; it pins the allowlist boundary.
const String _readOnlyRpcScenario = r'''
class _ScriptedClient implements ZfaVmServiceClient {
  int isolatesCalls = 0;
  int callAttempts = 0;
  final List<String> callTargets = <String>[];

  @override
  Future<List<ZfaVmIsolate>> isolates() async {
    isolatesCalls++;
    return <ZfaVmIsolate>[ZfaVmIsolate(id: 'isolates/1', name: 'main')];
  }

  @override
  Future<Map<String, Object?>> callExtension(
    String isolateId,
    String method,
    Map<String, Object?> args,
  ) async {
    callAttempts++;
    callTargets.add(isolateId);
    if (callAttempts == 1) {
      throw vm.RPCError('ext.zuraffa.$method', -32000, 'transient');
    }
    return <String, Object?>{'ok': true};
  }

  @override
  Future<void> close() async {}
}

Future<void> main() async {
  final readOnly = <String>['describe', 'tree', 'query', 'ui.query'];
  for (final extension in readOnly) {
    final client = _ScriptedClient();
    final driver = ZfaVmServiceE2eDriver.withClient(client);
    final first = await driver.call(extension);
    if (first['ok'] != true) {
      stderr.writeln('FAIL: $extension did not replay after an RPCError: '
          '$first');
      exit(1);
    }
    if (client.callTargets.length != 2 ||
        client.callTargets.any((t) => t != 'isolates/1')) {
      stderr.writeln('FAIL: $extension expected exactly one replay against '
          'isolates/1, got ${client.callTargets}');
      exit(1);
    }
    final isolatesAfterRetry = client.isolatesCalls;
    final second = await driver.call(extension);
    if (second['ok'] != true) {
      stderr.writeln('FAIL: a follow-up $extension did not succeed');
      exit(1);
    }
    if (client.isolatesCalls != isolatesAfterRetry) {
      stderr.writeln('FAIL: $extension cleared the cache and re-discovered '
          'after a successful same-isolate retry');
      exit(1);
    }
    if (client.callTargets.length != 3 ||
        client.callTargets.any((t) => t != 'isolates/1')) {
      stderr.writeln('FAIL: follow-up $extension did not hit isolates/1: '
          '${client.callTargets}');
      exit(1);
    }
  }
  print('ok');
}
''';

// Issue 2112: selection prefers an ext.zuraffa.* isolate over a
// main-named isolate lacking it; then a main-named isolate over an
// ext.flutter.* one; then the first non-service isolate. On the unfixed
// tree the first check fails (main wins) and this probe exits 1.
const String _selectOrderScenario = r'''
Future<void> main() async {
  // A non-app isolate registers ext.zuraffa.*; the main-named one does not.
  final pickedExt = selectMainFlutterIsolate(<ZfaVmIsolate>[
    ZfaVmIsolate(id: 'isolates/1', name: 'main'),
    ZfaVmIsolate(
      id: 'isolates/2',
      name: 'app-worker',
      extensionRPCs: <String>['ext.zuraffa.describe'],
    ),
    ZfaVmIsolate(id: 'isolates/3', name: 'kernel-worker'),
  ]);
  if (pickedExt != 'isolates/2') {
    stderr.writeln('FAIL: selectMainFlutterIsolate picked $pickedExt; '
        'an ext.zuraffa.* isolate must beat a main-named isolate lacking it');
    exit(1);
  }

  // With no ext.zuraffa.* anywhere, a main-named isolate beats ext.flutter.*
  final pickedMain = selectMainFlutterIsolate(<ZfaVmIsolate>[
    ZfaVmIsolate(id: 'isolates/1', name: 'main'),
    ZfaVmIsolate(
      id: 'isolates/2',
      name: 'helper',
      extensionRPCs: <String>['ext.flutter.tree'],
    ),
  ]);
  if (pickedMain != 'isolates/1') {
    stderr.writeln('FAIL: selectMainFlutterIsolate picked $pickedMain; '
        'a main-named isolate must beat an ext.flutter.* isolate when no '
        'ext.zuraffa.* exists');
    exit(1);
  }

  // With only runtime services plus a plain isolate, the plain one wins.
  final pickedFallback = selectMainFlutterIsolate(<ZfaVmIsolate>[
    ZfaVmIsolate(id: 'isolates/1', name: 'vm-service'),
    ZfaVmIsolate(id: 'isolates/2', name: 'worker'),
  ]);
  if (pickedFallback != 'isolates/2') {
    stderr.writeln('FAIL: selectMainFlutterIsolate picked $pickedFallback; '
        'the first non-service isolate must be the fallback');
    exit(1);
  }

  print('ok');
}
''';
