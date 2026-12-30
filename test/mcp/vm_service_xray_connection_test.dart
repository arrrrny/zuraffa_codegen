import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/vm_service_xray_connection.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  group('xrayWebSocketUri (#63)', () {
    test('turns the printed http VM service URI into a WebSocket URI', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181/abc=/')).toString(),
        'ws://127.0.0.1:8181/abc=/ws',
      );
    });

    test('adds the ws path when the printed URI has none', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181')).toString(),
        'ws://127.0.0.1:8181/ws',
      );
    });

    test('upgrades https to wss', () {
      expect(
        xrayWebSocketUri(Uri.parse('https://host/token=/')).toString(),
        'wss://host/token=/ws',
      );
    });

    test('passes an already-WebSocket URI through untouched', () {
      const uri = 'ws://127.0.0.1:8181/abc=/ws';
      expect(xrayWebSocketUri(Uri.parse(uri)).toString(), uri);
    });

    test('keeps a printed path that already ends in the /ws segment', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://127.0.0.1:8181/abc=/ws')).toString(),
        'ws://127.0.0.1:8181/abc=/ws',
      );
    });

    test('appends /ws to a path ending in ws but not the /ws segment', () {
      expect(
        xrayWebSocketUri(Uri.parse('http://host/abcws')).toString(),
        'ws://host/abcws/ws',
      );
    });

    test('rejects an unsupported scheme instead of guessing one', () {
      expect(
        () => xrayWebSocketUri(Uri.parse('unix:/tmp/vm.sock')),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('unsupported VM service URI scheme'),
          ),
        ),
      );
    });
  });

  group('xrayLibraryCandidates (#63)', () {
    test('maps library refs to bridge candidates, skipping id-less refs', () {
      final candidates = xrayLibraryCandidates([
        vm.LibraryRef(
          id: 'libs/1',
          uri: 'package:app/src/zfa_xray.dart',
          name: 'zfa_xray',
        ),
        vm.LibraryRef(id: null, uri: 'package:app/main.dart'),
        null,
      ]);

      expect(candidates, hasLength(1));
      expect(candidates.single.id, 'libs/1');
      expect(candidates.single.uri, 'package:app/src/zfa_xray.dart');
    });
  });

  group('xrayStringOf (#63)', () {
    test('reads the String an evaluate response carries', () {
      final response = vm.InstanceRef(
        kind: vm.InstanceKind.kString,
        id: 'objects/1',
        valueAsString: '{"records":[]}',
      );

      expect(xrayStringOf(response), '{"records":[]}');
    });

    test('an ErrorRef answer is not a String and says why', () {
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/2',
        message: 'zfaXrayQueryStoreJson is not defined',
      );

      expect(xrayStringOf(response), isNull);
      expect(xrayEvaluateFailure(response), contains('not defined'));
    });

    test('a non-string instance is not a String answer', () {
      final response = vm.InstanceRef(
        kind: vm.InstanceKind.kNull,
        id: 'objects/3',
        valueAsString: 'null',
      );

      expect(xrayStringOf(response), isNull);
      expect(xrayEvaluateFailure(response), contains('Null'));
    });
  });

  group('xrayEvaluateFailure message (#894)', () {
    test('truncates a long probe error to 200 characters and an ellipsis', () {
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/4',
        message: 'x' * 250,
      );

      expect(xrayEvaluateFailure(response), 'the probe raised ${'x' * 200}…');
    });

    test('keeps a probe error at the 200-character boundary intact', () {
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/5',
        message: 'y' * 200,
      );

      expect(xrayEvaluateFailure(response), 'the probe raised ${'y' * 200}');
    });

    test('flattens a multi-line probe error onto one trimmed line', () {
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/6',
        message: '  first\nsecond  ',
      );

      expect(xrayEvaluateFailure(response), 'the probe raised first second');
    });
  });

  group('xrayEvaluateFailure message briefing (#892)', () {
    test('keeps a one-line message of at most 200 characters whole', () {
      for (final length in [199, 200]) {
        final message = 'x' * length;
        final response = vm.ErrorRef(
          kind: 'UnhandledException',
          id: 'objects/$length',
          message: message,
        );

        expect(
          xrayEvaluateFailure(response),
          'the probe raised $message',
          reason: 'a $length-character message needs no truncation',
        );
      }
    });

    test('truncates a message past 200 characters with an ellipsis', () {
      final message = 'y' * 201;
      final response = vm.ErrorRef(
        kind: 'UnhandledException',
        id: 'objects/201',
        message: message,
      );

      expect(xrayEvaluateFailure(response), 'the probe raised ${'y' * 200}…');
    });
  });

  group('VmServiceXrayConnection (#63)', () {
    test('libraries() picks the seam-carrying isolate and caches it', () async {
      final vm = _scriptedVmService(
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-main'},
              {'type': '@Isolate', 'id': 'iso-seam'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-main',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/1',
                'uri': 'package:app/main.dart',
                'name': 'main',
              },
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-seam',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/2',
                'uri': 'package:app/src/zfa_xray.dart',
                'name': 'zfa_xray',
              },
            ],
          }),
        ],
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm,
      );

      final libraries = await connection.libraries();

      expect(libraries.single.id, 'libs/2');
      expect(libraries.single.uri, endsWith('zfa_xray.dart'));
      // Cached: a second call does not re-issue getVM.
      expect(await connection.libraries(), same(libraries));
      await connection.close();
    });

    test(
      'libraries() falls back to the first isolate when none has a seam',
      () async {
        final vm = _scriptedVmService(
          results: [
            _vmResult('getVM', {
              'type': 'VM',
              'isolates': [
                {'type': '@Isolate', 'id': 'iso-a'},
                {'type': '@Isolate', 'id': 'iso-b'},
              ],
            }),
            _vmResult('getIsolate', {
              'type': 'Isolate',
              'id': 'iso-a',
              'libraries': [
                {
                  'type': '@Library',
                  'id': 'libs/a',
                  'uri': 'package:app/main.dart',
                  'name': 'main',
                },
              ],
            }),
            _vmResult('getIsolate', {
              'type': 'Isolate',
              'id': 'iso-b',
              'libraries': [
                {
                  'type': '@Library',
                  'id': 'libs/b',
                  'uri': 'package:app/other.dart',
                  'name': 'other',
                },
              ],
            }),
          ],
        );
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:8181/abc=/',
          service: vm,
        );

        final libraries = await connection.libraries();

        expect(libraries.single.id, 'libs/a');
        await connection.close();
      },
    );

    test(
      'evaluateString() lazily selects an isolate then reads the answer',
      () async {
        final requests = <Map<String, Object?>>[];
        final vm = _scriptedVmService(
          requests: requests,
          results: [
            _vmResult('getVM', {
              'type': 'VM',
              'isolates': [
                {'type': '@Isolate', 'id': 'iso-seam'},
              ],
            }),
            _vmResult('getIsolate', {
              'type': 'Isolate',
              'id': 'iso-seam',
              'libraries': [
                {
                  'type': '@Library',
                  'id': 'libs/2',
                  'uri': 'package:app/src/zfa_xray.dart',
                  'name': 'zfa_xray',
                },
              ],
            }),
            _vmResult('evaluate', {
              'type': '@Instance',
              'kind': 'String',
              'id': 'objects/1',
              'valueAsString': '{"ok":true}',
            }),
          ],
        );
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:8181/abc=/',
          service: vm,
        );

        final answer = await connection.evaluateString(
          library: const XrayVmLibrary(
            id: 'libs/2',
            uri: 'package:app/src/zfa_xray.dart',
          ),
          expression: 'zfaXrayQueryStoreJson()',
        );

        expect(answer, '{"ok":true}');
        // The evaluate RPC binds the library as its target and the probe as
        // its expression (#896): a swapped pair must not survive.
        final evaluate = requests.singleWhere(
          (request) => request['method'] == 'evaluate',
        );
        final params = evaluate['params'] as Map<String, Object?>;
        expect(params['isolateId'], 'iso-seam');
        expect(params['targetId'], 'libs/2');
        expect(params['expression'], 'zfaXrayQueryStoreJson()');
        await connection.close();
      },
    );

    test('evaluateString() targets the selected isolate with the chosen '
        'library id', () async {
      final requests = <Map<String, Object?>>[];
      final vm = _scriptedVmService(
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-seam'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-seam',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/2',
                'uri': 'package:app/src/zfa_xray.dart',
                'name': 'zfa_xray',
              },
            ],
          }),
          _vmResult('evaluate', {
            'type': '@Instance',
            'kind': 'String',
            'id': 'objects/1',
            'valueAsString': '{"ok":true}',
          }),
        ],
        onRequest: requests.add,
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm,
      );

      await connection.evaluateString(
        library: const XrayVmLibrary(
          id: 'libs/2',
          uri: 'package:app/src/zfa_xray.dart',
        ),
        expression: 'zfaXrayQueryStoreJson()',
      );

      final evaluate = requests.singleWhere(
        (request) => request['method'] == 'evaluate',
      );
      final params = evaluate['params'] as Map<String, Object?>;
      expect(params['isolateId'], 'iso-seam');
      expect(params['targetId'], 'libs/2');
      expect(params['expression'], 'zfaXrayQueryStoreJson()');
      await connection.close();
    });

    test('evaluateString() names the library and the X-Ray failure on a '
        'non-String answer', () async {
      final vm = _scriptedVmService(
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-seam'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-seam',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/2',
                'uri': 'package:app/src/zfa_xray.dart',
                'name': 'zfa_xray',
              },
            ],
          }),
          _vmResult('evaluate', {
            'type': '@Instance',
            'kind': 'Null',
            'id': 'objects/3',
            'valueAsString': 'null',
          }),
        ],
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm,
      );

      await expectLater(
        connection.evaluateString(
          library: const XrayVmLibrary(
            id: 'libs/2',
            uri: 'package:app/src/zfa_xray.dart',
          ),
          expression: 'zfaXrayQueryStoreJson()',
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'package:app/src/zfa_xray.dart answered no X-Ray string: '
                    'the probe returned a Null, not a String',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'the probe must return jsonEncode of the documented object',
              ),
        ),
      );
      await connection.close();
    });

    test('evaluateString() reports a refused probe as a misuse error naming the library', () async {
      final vm = _scriptedVmService(
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-seam'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-seam',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/2',
                'uri': 'package:app/src/zfa_xray.dart',
                'name': 'zfa_xray',
              },
            ],
          }),
        ],
        errors: const {
          'evaluate': {'code': 113, 'message': 'Expression compilation error'},
        },
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm,
      );

      await expectLater(
        connection.evaluateString(
          library: const XrayVmLibrary(
            id: 'libs/2',
            uri: 'package:app/src/zfa_xray.dart',
          ),
          expression: 'zfaXrayQueryStoreJson()',
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'package:app/src/zfa_xray.dart refused the X-Ray probe: '
                    'Expression compilation error',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('zfa_xray.dart'),
              ),
        ),
      );
      await connection.close();
    });

    test(
      'an evaluate RPCError is a misuse error naming the top-level fix hint',
      () async {
        final vm = _scriptedVmService(
          results: [
            _vmResult('getVM', {
              'type': 'VM',
              'isolates': [
                {'type': '@Isolate', 'id': 'iso-seam'},
              ],
            }),
            _vmResult('getIsolate', {
              'type': 'Isolate',
              'id': 'iso-seam',
              'libraries': [
                {
                  'type': '@Library',
                  'id': 'libs/2',
                  'uri': 'package:app/src/zfa_xray.dart',
                  'name': 'zfa_xray',
                },
              ],
            }),
          ],
          errors: {
            'evaluate': {'code': -32601, 'message': 'method not found'},
          },
        );
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:8181/abc=/',
          service: vm,
        );

        await expectLater(
          connection.evaluateString(
            library: const XrayVmLibrary(
              id: 'libs/2',
              uri: 'package:app/src/zfa_xray.dart',
            ),
            expression: 'zfaXrayQueryStoreJson()',
          ),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  contains('refused the X-Ray probe: method not found'),
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'expose the probe as a top-level function in the library '
                      'ending "$kXraySeamLibrarySuffix", then retry',
                ),
          ),
        );
        await connection.close();
      },
    );

    test(
      'drops a disconnected service so it cannot poison the next call',
      () async {
        final responses = StreamController<dynamic>();
        final service = vm.VmService(responses.stream, (String message) {});
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:8181/abc=/',
          service: service,
        );

        expect(connection.isAttached, isTrue);
        await responses.close();
        await Future<void>.delayed(Duration.zero);

        expect(connection.isAttached, isFalse);
        await connection.close();
      },
    );

    test(
      'watches a service it connected itself: a dropped socket is forgotten',
      () async {
        // The seeded-service test above only proves the constructor's watch.
        // A connection opened lazily from dartUri goes through _connect(), and
        // that path must watch the service it opened too: otherwise a dropped
        // socket stays attached forever and every later RPC fails on it.
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final opened = Completer<WebSocket>();
        server.listen((request) async {
          final socket = await WebSocketTransformer.upgrade(request);
          opened.complete(socket);
          socket.listen((message) {
            final call = jsonDecode(message as String) as Map<String, Object?>;
            final result = switch (call['method']) {
              'getVM' => {
                'type': 'VM',
                'isolates': [
                  {'type': '@Isolate', 'id': 'iso-1'},
                ],
              },
              'getIsolate' => {
                'type': 'Isolate',
                'id': 'iso-1',
                'libraries': [
                  {
                    'type': '@Library',
                    'id': 'libs/1',
                    'uri': 'package:app/main.dart',
                    'name': 'main',
                  },
                ],
              },
              _ => <String, Object?>{},
            };
            socket.add(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': call['id'],
                'result': result,
              }),
            );
          });
        });
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:${server.port}/abc=/',
        );
        addTearDown(connection.close);

        final libraries = await connection.libraries();

        expect(libraries.single.id, 'libs/1');
        expect(connection.isAttached, isTrue);

        // The app goes away: its socket closes under the connection.
        await (await opened.future).close();
        await pumpEventQueue();

        expect(connection.isAttached, isFalse);
      },
    );
    test('a dropped connection during the probe is a misuse error, not a crash', () async {
      final responses = StreamController<dynamic>();
      final service = _DroppingVmService(responses.stream, (String message) {
        final request = jsonDecode(message) as Map<String, Object?>;
        final method = request['method'] as String;
        final result = switch (method) {
          'getVM' => {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-seam'},
            ],
          },
          'getIsolate' => {
            'type': 'Isolate',
            'id': 'iso-seam',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/2',
                'uri': 'package:app/src/zfa_xray.dart',
                'name': 'zfa_xray',
              },
            ],
          },
          _ => <String, Object?>{},
        };
        responses.add(
          jsonEncode({'jsonrpc': '2.0', 'id': request['id'], 'result': result}),
        );
      });
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: service,
      );

      await expectLater(
        connection.evaluateString(
          library: const XrayVmLibrary(
            id: 'libs/2',
            uri: 'package:app/src/zfa_xray.dart',
          ),
          expression: 'zfaXrayQueryStoreJson()',
        ),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'package:app/src/zfa_xray.dart dropped the connection during '
                    'the X-Ray probe: Bad state: The WebSocket connection was '
                    'closed',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('may have restarted'),
              ),
        ),
      );
      await connection.close();
      await responses.close();
    });

    test('a refused connect is a misuse error quoting the printed --vm-service URI', () async {
      // Port 1 has no listener, so the WebSocket connect fails immediately
      // with a refused connection instead of waiting for the timeout.
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:1/token=/',
        connectTimeout: const Duration(seconds: 5),
      );

      await expectLater(
        connection.libraries(),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('cannot connect to the VM service'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                equals(
                  'pass the --vm-service URI the app printed, e.g. '
                  '--vm-service http://127.0.0.1:8181/TOKEN=/',
                ),
              ),
        ),
      );
      await connection.close();
    });

    test('close() is part of the XrayVmConnection contract', () async {
      final responses = StreamController<dynamic>();
      final XrayVmConnection connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm.VmService(responses.stream, (String message) {}),
      );

      await connection.close();

      expect((connection as VmServiceXrayConnection).isAttached, isFalse);
      await responses.close();
    });

    test('the default connect timeout bounds the first RPC at ten seconds', () {
      // Without this assertion a negative default still builds a connection
      // and every test that passes its own timeout stays green (#893).
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
      );

      expect(connection.connectTimeout, const Duration(seconds: 10));
      expect(connection.connectTimeout, greaterThan(Duration.zero));
    });

    test('a connect timeout names the printed flag and the listening service '
        'as the fix', () async {
      // The server accepts the TCP connection but never answers the
      // WebSocket handshake, so vmServiceConnectUri stays pending until the
      // connection's own timeout fires.
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final accepted = <Socket>[];
      final subscription = server.listen(accepted.add);
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:${server.port}/abc=/',
        connectTimeout: const Duration(seconds: 1),
      );
      try {
        await expectLater(
          connection.libraries(),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  'timed out after 1s connecting to the VM service at '
                      'ws://127.0.0.1:${server.port}/abc=/ws',
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'check the URI the app printed (--vm-service) and that '
                      'the VM service is still listening',
                ),
          ),
        );
      } finally {
        for (final socket in accepted) {
          socket.destroy();
        }
        await subscription.cancel();
        await server.close();
      }
    });
  });

  group('VmServiceXrayConnection RPC hygiene (#1190)', () {
    test('a getVM that never answers times out as a misuse error', () async {
      final responses = StreamController<dynamic>();
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: vm.VmService(responses.stream, (String message) {}),
        rpcTimeout: const Duration(milliseconds: 50),
      );

      await expectLater(
        connection.libraries(),
        throwsA(
          isA<ZfaMisuseError>()
              .having((error) => error.message, 'message', contains('getVM'))
              .having(
                (error) => error.message,
                'message',
                contains('did not answer'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('breakpoint'),
              ),
        ),
      );
      await connection.close();
      await responses.close();
    });

    test(
      'an evaluate that never answers times out as a misuse error',
      () async {
        final responses = StreamController<dynamic>();
        final service = _SilentEvaluateVmService(responses.stream, (message) {
          final request = jsonDecode(message) as Map<String, Object?>;
          final result = switch (request['method']) {
            'getVM' => {
              'type': 'VM',
              'isolates': [
                {'type': '@Isolate', 'id': 'iso-seam'},
              ],
            },
            'getIsolate' => {
              'type': 'Isolate',
              'id': 'iso-seam',
              'libraries': [
                {
                  'type': '@Library',
                  'id': 'libs/2',
                  'uri': 'package:app/src/zfa_xray.dart',
                  'name': 'zfa_xray',
                },
              ],
            },
            _ => <String, Object?>{},
          };
          responses.add(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': request['id'],
              'result': result,
            }),
          );
        });
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:8181/abc=/',
          service: service,
          rpcTimeout: const Duration(milliseconds: 50),
        );

        await expectLater(
          connection.evaluateString(
            library: const XrayVmLibrary(
              id: 'libs/2',
              uri: 'package:app/src/zfa_xray.dart',
            ),
            expression: 'zfaXrayQueryStoreJson()',
          ),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  contains('evaluate'),
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  contains('breakpoint'),
                ),
          ),
        );
        await connection.close();
        await responses.close();
      },
    );

    test('the default rpc timeout bounds an RPC at fifteen seconds', () {
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
      );

      expect(connection.rpcTimeout, const Duration(seconds: 15));
      expect(connection.rpcTimeout, greaterThan(Duration.zero));
    });

    test(
      'evaluateString() re-resolves the isolate after a reconnect',
      () async {
        final evaluateTargets = <Object?>[];
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        WebSocket? socket;
        addTearDown(() => socket?.close());
        server.listen((request) async {
          socket = await WebSocketTransformer.upgrade(request);
          socket!.listen((message) {
            final call = jsonDecode(message as String) as Map<String, Object?>;
            final params = call['params'] as Map<String, Object?>? ?? const {};
            final result = switch (call['method']) {
              'getVM' => {
                'type': 'VM',
                'isolates': [
                  {'type': '@Isolate', 'id': 'iso-new'},
                ],
              },
              'getIsolate' => {
                'type': 'Isolate',
                'id': 'iso-new',
                'libraries': [
                  {
                    'type': '@Library',
                    'id': 'libs/2',
                    'uri': 'package:app/src/zfa_xray.dart',
                    'name': 'zfa_xray',
                  },
                ],
              },
              'evaluate' => {
                'type': '@Instance',
                'kind': 'String',
                'id': 'objects/1',
                'valueAsString': '{"ok":true}',
              },
              _ => <String, Object?>{},
            };
            if (call['method'] == 'evaluate') {
              evaluateTargets.add(params['isolateId']);
            }
            socket!.add(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': call['id'],
                'result': result,
              }),
            );
          });
        });
        final responses = StreamController<dynamic>();
        addTearDown(responses.close);
        final oldService = _DroppingAfterIsolateVmService(
          responses,
          responses.stream,
          (message) {
            final request = jsonDecode(message) as Map<String, Object?>;
            final result = switch (request['method']) {
              'getVM' => {
                'type': 'VM',
                'isolates': [
                  {'type': '@Isolate', 'id': 'iso-old'},
                ],
              },
              'getIsolate' => {
                'type': 'Isolate',
                'id': 'iso-old',
                'libraries': [
                  {
                    'type': '@Library',
                    'id': 'libs/2',
                    'uri': 'package:app/src/zfa_xray.dart',
                    'name': 'zfa_xray',
                  },
                ],
              },
              _ => <String, Object?>{},
            };
            responses.add(
              jsonEncode({
                'jsonrpc': '2.0',
                'id': request['id'],
                'result': result,
              }),
            );
          },
        );
        final connection = VmServiceXrayConnection(
          dartUri: 'http://127.0.0.1:${server.port}/abc=/',
          service: oldService,
        );
        addTearDown(connection.close);

        final answer = await connection.evaluateString(
          library: const XrayVmLibrary(
            id: 'libs/2',
            uri: 'package:app/src/zfa_xray.dart',
          ),
          expression: 'zfaXrayQueryStoreJson()',
        );

        expect(answer, '{"ok":true}');
        expect(evaluateTargets, ['iso-new']);
      },
    );
  });

  group('xrayDartUriFromArgs (#63)', () {
    test('reads the --vm-service flag in both spellings', () {
      expect(
        xrayDartUriFromArgs(['--vm-service', 'http://127.0.0.1:8181/abc=/']),
        'http://127.0.0.1:8181/abc=/',
      );
      expect(
        xrayDartUriFromArgs(['--vm-service=http://127.0.0.1:8181/abc=/']),
        'http://127.0.0.1:8181/abc=/',
      );
    });

    test('falls back to VM_SERVICE_URL when the flag is absent', () {
      expect(
        xrayDartUriFromArgs(
          const [],
          env: const {'VM_SERVICE_URL': 'http://127.0.0.1:9000/t=/ '},
        ),
        'http://127.0.0.1:9000/t=/',
      );
    });

    test('reports no URI when neither the flag nor the env carries one', () {
      expect(xrayDartUriFromArgs(const ['--other']), isNull);
    });

    test('a trailing --vm-service flag without a value is ignored', () {
      expect(xrayDartUriFromArgs(const ['--vm-service']), isNull);
      expect(
        xrayDartUriFromArgs(
          const ['--other', '--vm-service'],
          env: const {'VM_SERVICE_URL': 'http://env/'},
        ),
        'http://env/',
      );
    });

    test('a flag wins over the environment', () {
      expect(
        xrayDartUriFromArgs(
          ['--vm-service', 'http://flag/'],
          env: const {'VM_SERVICE_URL': 'http://env/'},
        ),
        'http://flag/',
      );
    });

    test(
      'a trailing --vm-service with no value is never read past the end',
      () {
        expect(xrayDartUriFromArgs(const ['--vm-service']), isNull);
        expect(
          xrayDartUriFromArgs(
            const ['--vm-service'],
            env: const {'VM_SERVICE_URL': 'http://env/'},
          ),
          'http://env/',
        );
      },
    );

    test('a non-flag argument never contributes its neighbour as a URI', () {
      expect(
        xrayDartUriFromArgs(const ['--other', 'http://not-the-flag/']),
        isNull,
      );
    });
  });

  group('VmServiceXrayConnection loopback guard (#2063)', () {
    test('rejects a non-loopback http VM service URI by default', () {
      expect(
        () => VmServiceXrayConnection(dartUri: 'http://10.0.0.5:8181/abc=/'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a non-loopback https VM service URI by default', () {
      expect(
        () => VmServiceXrayConnection(dartUri: 'https://example.com:8181/abc=/'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('rejects a non-loopback ws VM service URI by default', () {
      expect(
        () => VmServiceXrayConnection(dartUri: 'ws://10.0.0.5:8181/abc=/ws'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('allows loopback hosts by default (construction is not a connection)',
        () {
      expect(
        () => VmServiceXrayConnection(dartUri: 'http://127.0.0.1:8181/abc=/'),
        returnsNormally,
      );
      expect(
        () => VmServiceXrayConnection(dartUri: 'http://localhost:8181/abc=/'),
        returnsNormally,
      );
      expect(
        () => VmServiceXrayConnection(dartUri: 'http://[::1]:8181/abc=/'),
        returnsNormally,
      );
    });
  });

  group('VmServiceXrayConnection close vs _connect (#2063)', () {
    test('close() while _connect() is pending disposes the late socket, '
        'not leak it', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final release = Completer<void>();
      final lateSocketClosed = Completer<void>();
      server.listen((request) async {
        // Hold the WebSocket handshake open until the test closes the
        // connection, so the client's _connect() is pending when close()
        // runs and lands after it. Once released, answer like a minimal VM
        // service so an unfixed build would select an isolate (leaking the
        // late socket) instead of stalling on an unanswered RPC.
        await release.future;
        final socket = await WebSocketTransformer.upgrade(request);
        socket.listen(
          (message) {
            final call = jsonDecode(message as String) as Map<String, Object?>;
            final result = switch (call['method']) {
              'getVM' => {
                'type': 'VM',
                'isolates': [{'type': '@Isolate', 'id': 'iso-1'}],
              },
              'getIsolate' => {
                'type': 'Isolate',
                'id': 'iso-1',
                'libraries': [
                  {
                    'type': '@Library',
                    'id': 'libs/1',
                    'uri': 'package:app/main.dart',
                    'name': 'main',
                  },
                ],
              },
              _ => <String, Object?>{},
            };
            socket.add(
              jsonEncode({'jsonrpc': '2.0', 'id': call['id'], 'result': result}),
            );
          },
          onDone: () {
            if (!lateSocketClosed.isCompleted) lateSocketClosed.complete();
          },
          onError: (_) {
            if (!lateSocketClosed.isCompleted) lateSocketClosed.complete();
          },
        );
      });

      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:${server.port}/abc=/',
      );
      // _connect() is pending: the server has not completed the handshake.
      final pending = connection.libraries();
      await connection.close(); // the closed guard; nothing is attached yet
      release.complete(); // the handshake lands; _connect() must discard it

      await expectLater(
        pending,
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'connection closed during connect',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'create a new connection instead of reusing a closed one',
              ),
        ),
      );
      expect(connection.isAttached, isFalse);
      // The late socket was disposed, not left open: the server sees it close.
      await lateSocketClosed.future.timeout(const Duration(seconds: 5));
    });
  });

  group('VmServiceXrayConnection isolate discovery (#2063)', () {
    test('a timed-out isolate does not stop inspecting the later isolates',
        () async {
      final service = _scriptedWithSilentGetIsolate(
        silentId: 'iso-slow',
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-slow'},
              {'type': '@Isolate', 'id': 'iso-fast'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-fast',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/fast',
                'uri': 'package:app/fast.dart',
                'name': 'fast',
              },
            ],
          }),
        ],
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: service,
        rpcTimeout: const Duration(milliseconds: 200),
      );

      final libraries = await connection.libraries();

      expect(libraries.single.id, 'libs/fast');
      await connection.close();
    });

    test('a non-RPCError from one getIsolate does not abort the scan',
        () async {
      final service = _scriptedWithGetIsolateFailure(
        boomingId: 'iso-boom',
        results: [
          _vmResult('getVM', {
            'type': 'VM',
            'isolates': [
              {'type': '@Isolate', 'id': 'iso-boom'},
              {'type': '@Isolate', 'id': 'iso-fast'},
            ],
          }),
          _vmResult('getIsolate', {
            'type': 'Isolate',
            'id': 'iso-fast',
            'libraries': [
              {
                'type': '@Library',
                'id': 'libs/fast',
                'uri': 'package:app/fast.dart',
                'name': 'fast',
              },
            ],
          }),
        ],
      );
      final connection = VmServiceXrayConnection(
        dartUri: 'http://127.0.0.1:8181/abc=/',
        service: service,
      );

      final libraries = await connection.libraries();

      expect(libraries.single.id, 'libs/fast');
      await connection.close();
    });
  });
}

/// A [vm.VmService] whose `evaluate` fails the way a dead socket does: a
/// plain [StateError], never an [vm.RPCError].
final class _DroppingVmService extends vm.VmService {
  _DroppingVmService(super.inStream, super.writeMessage);

  @override
  Future<vm.Response> evaluate(
    String isolateId,
    String targetId,
    String expression, {
    Map<String, String>? scope,
    bool? disableBreakpoints,
    String? idZoneId,
  }) => throw StateError('The WebSocket connection was closed');
}

/// A [vm.VmService] whose `evaluate` never answers, like a wedged VM.
final class _SilentEvaluateVmService extends vm.VmService {
  _SilentEvaluateVmService(super.inStream, super.writeMessage);

  @override
  Future<vm.Response> evaluate(
    String isolateId,
    String targetId,
    String expression, {
    Map<String, String>? scope,
    bool? disableBreakpoints,
    String? idZoneId,
  }) => Completer<vm.Response>().future;
}

/// A [vm.VmService] that drops its socket right after answering getIsolate.
final class _DroppingAfterIsolateVmService extends vm.VmService {
  _DroppingAfterIsolateVmService(
    this.responses,
    super.inStream,
    super.writeMessage,
  );

  final StreamController<dynamic> responses;

  @override
  Future<vm.Isolate> getIsolate(String isolateId) async {
    final isolate = await super.getIsolate(isolateId);
    // The app goes away while the selection is still in flight: the isolate
    // id just resolved belongs to a session that no longer exists.
    unawaited(responses.close());
    await Future<void>.delayed(Duration.zero);
    return isolate;
  }
}

/// One scripted RPC reply: the [method] and the `result` payload it answers.
({String method, Map<String, Object?> result}) _vmResult(
  String method,
  Map<String, Object?> result,
) => (method: method, result: result);

/// A real [vm.VmService] wired to an in-memory transport that answers each
/// written request with the next scripted [results] entry of the same method.
///
/// The request's own `id` is echoed onto the response so the client's
/// future completes; the scripted order is the order the client calls in.
/// A [method] named in [errors] answers a JSON-RPC error instead, which the
/// client surfaces as an [vm.RPCError].
vm.VmService _scriptedVmService({
  required List<({String method, Map<String, Object?> result})> results,
  List<Map<String, Object?>>? requests,
  Map<String, Map<String, Object?>> errors = const {},
  void Function(Map<String, Object?> request)? onRequest,
}) {
  final responses = StreamController<dynamic>();
  final byMethod = <String, List<Map<String, Object?>>>{};
  for (final entry in results) {
    byMethod.putIfAbsent(entry.method, () => []).add(entry.result);
  }
  return vm.VmService(responses.stream, (String message) {
    final request = jsonDecode(message) as Map<String, Object?>;
    requests?.add(request);
    onRequest?.call(request);
    final method = request['method'] as String;
    final id = request['id'];
    final error = errors[method];
    if (error != null) {
      responses.add(jsonEncode({'jsonrpc': '2.0', 'id': id, 'error': error}));
      return;
    }
    final queue = byMethod[method];
    final result = (queue != null && queue.isNotEmpty)
        ? queue.removeAt(0)
        : <String, Object?>{};
    responses.add(jsonEncode({'jsonrpc': '2.0', 'id': id, 'result': result}));
  }, disposeHandler: responses.close);
}

/// A scripted [vm.VmService] whose `getIsolate` throws a plain [StateError]
/// (a non-`RPCError`, the shape a dead socket produces) for [boomingId] and
/// delegates every other RPC to the scripted transport it carries (#2063).
vm.VmService _scriptedWithGetIsolateFailure({
  required String boomingId,
  required List<({String method, Map<String, Object?> result})> results,
}) {
  final responses = StreamController<dynamic>();
  final byMethod = <String, List<Map<String, Object?>>>{};
  for (final entry in results) {
    byMethod.putIfAbsent(entry.method, () => []).add(entry.result);
  }
  return _GetIsolateFailureVmService(
    responses.stream,
    (String message) {
      final request = jsonDecode(message) as Map<String, Object?>;
      final method = request['method'] as String;
      final id = request['id'];
      final queue = byMethod[method];
      final result = (queue != null && queue.isNotEmpty)
          ? queue.removeAt(0)
          : <String, Object?>{};
      responses.add(jsonEncode({'jsonrpc': '2.0', 'id': id, 'result': result}));
    },
    responses,
    boomingId,
  );
}

/// A scripted transport whose `getIsolate` throws a plain [StateError] for
/// [boomingId] — a non-`RPCError` — while every other isolate's `getIsolate`
/// and every other RPC go through the real service path on the same transport.
final class _GetIsolateFailureVmService extends vm.VmService {
  _GetIsolateFailureVmService(
    Stream<dynamic> inStream,
    void Function(String message) writeMessage,
    StreamController<dynamic> responses,
    String boomingId,
  ) : _responses = responses,
       _boomingId = boomingId,
       super(inStream, writeMessage, disposeHandler: responses.close);

  final StreamController<dynamic> _responses;
  final String _boomingId;

  @override
  Future<vm.Isolate> getIsolate(String isolateId) async {
    if (isolateId == _boomingId) {
      throw StateError('The WebSocket connection was closed');
    }
    return super.getIsolate(isolateId);
  }
}

/// A scripted transport whose `getIsolate` never answers for [silentId] — a
/// paused isolate — while every other RPC goes through the real service path
/// on the same transport (#2063).
vm.VmService _scriptedWithSilentGetIsolate({
  required String silentId,
  required List<({String method, Map<String, Object?> result})> results,
}) {
  final responses = StreamController<dynamic>();
  final byMethod = <String, List<Map<String, Object?>>>{};
  for (final entry in results) {
    byMethod.putIfAbsent(entry.method, () => []).add(entry.result);
  }
  return _SilentGetIsolateVmService(
    responses.stream,
    (String message) {
      final request = jsonDecode(message) as Map<String, Object?>;
      final method = request['method'] as String;
      final id = request['id'];
      final queue = byMethod[method];
      final result = (queue != null && queue.isNotEmpty)
          ? queue.removeAt(0)
          : <String, Object?>{};
      responses.add(jsonEncode({'jsonrpc': '2.0', 'id': id, 'result': result}));
    },
    responses,
    silentId,
  );
}

/// A scripted transport whose `getIsolate` for [silentId] never completes, so
/// the client's per-isolate timeout fires, while every other RPC goes through
/// the real service path on the same transport.
final class _SilentGetIsolateVmService extends vm.VmService {
  _SilentGetIsolateVmService(
    Stream<dynamic> inStream,
    void Function(String message) writeMessage,
    StreamController<dynamic> responses,
    String silentId,
  ) : _responses = responses,
       _silentId = silentId,
       super(inStream, writeMessage, disposeHandler: responses.close);

  final StreamController<dynamic> _responses;
  final String _silentId;

  @override
  Future<vm.Isolate> getIsolate(String isolateId) {
    if (isolateId == _silentId) {
      // A paused isolate never answers: the client must time out on it.
      return Completer<vm.Isolate>().future;
    }
    return super.getIsolate(isolateId);
  }
}
