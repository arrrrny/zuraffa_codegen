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
    test('replays an RPCError only against the intended isolate, else reports unknown', () {
      expect(vm, contains('final discovered = await _isolate();'));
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
      // The replay still happens, but only after the same-isolate check passes.
      expect(
        vm.indexOf('if (discovered != isolateId) {'),
        lessThan(vm.indexOf('_isolateId = null;')),
        reason: 'the replay is gated behind the same-isolate check',
      );
    });

    test(
      'caches the main isolate and refuses a VM with no Flutter isolate',
      () {
        // Mutation survivor: builtin.op.eq_0 flipped the null guard at
        // lib/src/self_host/zuraffa_flutter_testing_vm.dart:346
        // (`if (selected == null)` -> `if (selected != null)`), which throws
        // ZfaE2eUnavailable on every discovered isolate and caches a null
        // `_isolateId`. No assertion reached that guard, so pin the emitted
        // block and forbid the flipped form (issue #1639).
        expect(
          vm,
          contains(r'''
    final cached = _isolateId;
    if (cached != null) return cached;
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
    return _isolateId = selected;'''),
        );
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
    test('prefers main, then ext.zuraffa, then ext.flutter', () {
      expect(
        vm,
        contains(
          'String? selectMainFlutterIsolate(Iterable<ZfaVmIsolate> isolates)',
        ),
      );
      expect(vm, contains("if (isolate.name == 'main') return isolate.id;"));
      expect(vm, contains("const <String>['ext.zuraffa.', 'ext.flutter.']"));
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
      // Negating the prefix guard selects the first isolate that does NOT
      // register the prefix, and the old substring assertions still matched
      // the negated form. Pin the exact guard and forbid its negation so the
      // flip cannot survive (issue #1644).
      expect(
        vm,
        contains(
          'if (isolate.extensionRPCs.any((name) => name.startsWith(prefix))) {',
        ),
      );
      expect(
        vm,
        isNot(
          contains(
            'if (!(isolate.extensionRPCs.any((name) => name.startsWith(prefix)))) {',
          ),
        ),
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

      test('LiveVmServiceClient passes the envelope through to the VM service (no re-wrap)', () {
        expect(
          vm,
          contains(
            "args: <String, String>{'request': args['request'] as String},",
          ),
          reason: 'the live client consumes the envelope the driver produced',
        );
        expect(
          vm,
          isNot(
            contains("args: <String, String>{'request': jsonEncode(args)},"),
          ),
          reason: 'LiveVmServiceClient must not re-wrap an envelope (double envelope)',
        );
      });

      test('a live ext.zuraffa.* round trip carries one envelope', () async {
        final classes = <String>[
          _extractClass(vm, 'final class ZfaVmIsolate'),
          _extractClass(vm, 'abstract interface class ZfaVmServiceClient'),
          _extractClass(vm, 'final class LiveVmServiceClient'),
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
