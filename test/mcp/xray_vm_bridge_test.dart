import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

/// The live-VM double: answers from [answer] and records every expression the
/// bridge evaluated, so the probe request is asserted without a real VM.
final class _FakeXrayVm implements XrayVmConnection {
  _FakeXrayVm({List<XrayVmLibrary>? available, this.answer})
    : available =
          available ??
          const [
            XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
          ];

  /// The libraries the target isolate reports.
  final List<XrayVmLibrary> available;

  /// The JSON text the app seam returns; `null` means the probe is not
  /// defined in that library, which the bridge must survive.
  final String? Function(XrayVmLibrary library, String expression)? answer;

  /// Every `(library uri, expression)` pair the bridge evaluated, in order.
  final List<(String, String)> evaluated = [];

  @override
  Future<List<XrayVmLibrary>> libraries() async => available;

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async {
    evaluated.add((library.uri, expression));
    final text = answer?.call(library, expression);
    if (text == null) {
      throw ZfaMisuseError(
        'no such probe in ${library.uri}',
        fixHint: 'emit the X-Ray probe library',
      );
    }
    return text;
  }

  /// Whether the bridge released this connection.
  bool closed = false;

  @override
  Future<void> close() async {
    closed = true;
  }
}

/// The JSON payload the bridge embedded in the one `'…'` literal of
/// [expression], decoded exactly as the app's evaluator would (proves the
/// quoting is lossless, not merely escaped).
Map<String, Object?> _payloadOf(String expression) {
  final open = expression.indexOf("('");
  final close = expression.lastIndexOf("')");
  expect(open, greaterThan(0), reason: 'probe literal not found: $expression');
  expect(close, greaterThan(open), reason: 'probe literal not closed');
  final literal = expression.substring(open + 2, close);
  final unescaped = literal
      .replaceAll(r'\\', '\u0000')
      .replaceAll(r"\'", "'")
      .replaceAll(r'\$', r'$')
      .replaceAll(r'\n', '\n')
      .replaceAll(r'\r', '\r')
      .replaceAll('\u0000', r'\');
  return jsonDecode(unescaped) as Map<String, Object?>;
}

void main() {
  group('XrayVmBridge.queryStore (#63)', () {
    test('returns the live records the app seam reports', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'store': 'Product',
          'total': 2,
          'records': [
            {
              'key': 'sku-1',
              'value': {'id': 'sku-1', 'price': 10},
            },
            {
              'key': 'sku-2',
              'value': {'id': 'sku-2', 'price': 20},
            },
          ],
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      final result = await bridge.queryStore(
        XrayStoreQuery(
          store: 'Product',
          where: const [
            {'field': '/price', 'op': 'lt', 'value': 100},
          ],
          orderBy: const [
            {'field': '/price', 'descending': true},
          ],
          limit: 2,
          offset: 0,
        ),
      );

      expect(result.store, 'Product');
      expect(result.total, 2);
      expect(result.records.map((record) => record.key), ['sku-1', 'sku-2']);
      expect(result.records.first.value, {'id': 'sku-1', 'price': 10});
      expect(result.toJson()['count'], 2);
    });

    test(
      'sends the typed query as wire predicates on the store seam',
      () async {
        final vm = _FakeXrayVm(
          answer: (_, _) =>
              jsonEncode({'store': 'Product', 'records': <Object?>[]}),
        );
        final bridge = XrayVmBridge(connection: vm);

        await bridge.queryStore(
          XrayStoreQuery(
            store: 'Product',
            where: const [
              {'field': '/price', 'op': 'lt', 'value': 100},
              {'field': '/inStock', 'op': 'eq', 'value': true},
            ],
            orderBy: const [
              {'field': '/price', 'descending': false},
            ],
            limit: 5,
            offset: 10,
          ),
        );

        expect(vm.evaluated, hasLength(1));
        final (uri, expression) = vm.evaluated.single;
        expect(uri, 'package:app/src/zfa_xray.dart');
        expect(expression, startsWith('$kXrayQueryStoreProbe('));
        expect(_payloadOf(expression), {
          'store': 'Product',
          'where': [
            {'field': '/price', 'op': 'lt', 'value': 100},
            {'field': '/inStock', 'op': 'eq', 'value': true},
          ],
          'orderBy': [
            {'field': '/price', 'descending': false},
          ],
          'limit': 5,
          'offset': 10,
        });
      },
    );

    test('a query with no predicates sends only the store', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) =>
            jsonEncode({'store': 'Product', 'records': <Object?>[]}),
      );
      final bridge = XrayVmBridge(connection: vm);

      final result = await bridge.queryStore(XrayStoreQuery(store: 'Product'));

      expect(result.records, isEmpty);
      expect(result.total, 0);
      expect(_payloadOf(vm.evaluated.single.$2), {'store': 'Product'});
    });

    test('rejects an unknown filter op before it reaches the app', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'field': '/price', 'op': 'lessThan', 'value': 100},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having((error) => error.message, 'message', contains('lessThan'))
              .having(
                (error) => error.fixHint,
                'fixHint',
                'use the op the Zorphy filter emits: "eq" is equality, "lt" '
                    'is less-than, "lte"/"gt"/"gte" complete the range, '
                    '"contains"/"startsWith" are string tests, '
                    '"isNull"/"isNotNull" take no value; allowed ops: '
                    '${kXrayFilterOps.join(', ')}',
              ),
        ),
      );
    });

    test('rejects a non-boolean descending before it reaches the app', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'orderBy': [
            {'field': '/price', 'descending': 'yes'},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('non-boolean'),
              )
              .having((error) => error.fixHint, 'fixHint', contains('true')),
        ),
      );
    });

    test('rejects a non-object predicate entry with the pointer example', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': ['/price'],
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('entries must be objects'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('{"field":"/price","op":"lt","value":100}'),
              ),
        ),
      );
    });

    test(
      'rejects a non-list predicate collection with the pointer example',
      () {
        expect(
          () => XrayStoreQuery.parse({
            'store': 'Product',
            'where': {'field': '/price', 'op': 'lt', 'value': 100},
          }),
          throwsA(
            isA<ZfaMisuseError>()
                .having((error) => error.message, 'message', contains('where'))
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  contains('"field":"/price"'),
                ),
          ),
        );
      },
    );

    test(
      'rejects a non-list predicate collection with its example payload',
      () {
        expect(
          () =>
              XrayStoreQuery.parse({'store': 'Product', 'where': 'not a list'}),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  contains('"where" must be a list'),
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  contains(
                    '"where":[{"field":"/price","op":"lt","value":100}]',
                  ),
                ),
          ),
        );
      },
    );

    test('rejects a where entry without a field JSON pointer', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'field': '*price', 'op': 'eq', 'value': 100},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('field JSON pointer'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('e.g. {"field":"/price","op":"lt","value":100}'),
              ),
        ),
      );
    });

    test('rejects an orderBy entry without a field JSON pointer', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'orderBy': [
            {'field': 'price', 'descending': true},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('field JSON pointer'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('e.g. {"field":"/price","descending":true}'),
              ),
        ),
      );
    });

    test('requires a store name', () {
      expect(
        () => XrayStoreQuery.parse(const {}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.fixHint,
            'fixHint',
            contains('Product'),
          ),
        ),
      );
    });

    test('rejects a negative limit', () {
      expect(
        () => XrayStoreQuery.parse({'store': 'Product', 'limit': -1}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"limit" must be a non-negative integer, got -1',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('e.g. "limit": 10'),
              ),
        ),
      );
    });

    test('rejects a negative offset', () {
      expect(
        () => XrayStoreQuery.parse({'store': 'Product', 'offset': -1}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.fixHint,
            'fixHint',
            contains('e.g. "offset": 10'),
          ),
        ),
      );
    });

    test('fails honestly when the app carries no X-Ray seam', () async {
      final vm = _FakeXrayVm(
        available: const [
          XrayVmLibrary(id: 'libs/1', uri: 'package:app/main.dart'),
          XrayVmLibrary(id: 'libs/2', uri: 'dart:core'),
        ],
        answer: (_, _) => '{}',
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                allOf(
                  contains(kXraySeamLibrarySuffix),
                  contains('carries no X-Ray probe library'),
                  contains('no X-Ray probe library'),
                ),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                allOf(
                  contains('run the app with the v8 X-Ray probe enabled'),
                  contains('zfa_xray'),
                  contains(kXrayQueryStoreProbe),
                  contains(kXrayDispatchIntentProbe),
                ),
              ),
        ),
      );
      expect(vm.evaluated, isEmpty);
    });

    test('names every refusing seam library when none can answer', () async {
      final vm = _FakeXrayVm(
        available: const [
          XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
          XrayVmLibrary(id: 'libs/2', uri: 'package:app/other/zfa_xray.dart'),
        ],
        answer: (_, _) => null,
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                allOf(
                  contains('no X-Ray seam library could answer'),
                  contains(
                    'package:app/other/zfa_xray.dart: no such probe in '
                    'package:app/other/zfa_xray.dart; '
                    'package:app/src/zfa_xray.dart: no such probe in '
                    'package:app/src/zfa_xray.dart',
                  ),
                ),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                allOf(
                  contains('as a top-level function in the library ending'),
                  contains('"$kXraySeamLibrarySuffix"'),
                  contains('debug/JIT VM'),
                ),
              ),
        ),
      );
      expect(vm.evaluated, hasLength(2));
    });

    test('surfaces the app-side error payload as a misuse error', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'error': 'no store registered for "Product"',
          'fixHint': 'register the store on the app ZfaTypeRegistry',
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains('no store registered'),
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('ZfaTypeRegistry'),
              ),
        ),
      );
    });

    for (final (label, payload) in [
      (
        'the error payload has none',
        {'error': 'no store registered for "Product"'},
      ),
      (
        'the payload hint is empty',
        {'error': 'no store registered for "Product"', 'fixHint': ''},
      ),
    ]) {
      test('falls back to the generic hint when $label', () async {
        final vm = _FakeXrayVm(answer: (_, _) => jsonEncode(payload));
        final bridge = XrayVmBridge(connection: vm);

        await expectLater(
          bridge.queryStore(XrayStoreQuery(store: 'Product')),
          throwsA(
            isA<ZfaMisuseError>().having(
              (error) => error.fixHint,
              'fixHint',
              equals(
                'fix the app-side probe failure the message names, then retry',
              ),
            ),
          ),
        );
      });
    }

    test('rejects a non-JSON answer instead of guessing records', () async {
      final vm = _FakeXrayVm(answer: (_, _) => 'null');
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('JSON object'),
          ),
        ),
      );
    });

    test('caps a long answer at 200 characters in the brief', () async {
      final answer = '${'a' * 200}${'b' * 50}';
      final vm = _FakeXrayVm(answer: (_, _) => answer);
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            allOf(contains('${'a' * 200}…'), isNot(contains('${'a' * 200}b'))),
          ),
        ),
      );
    });

    test(
      'rejects an answer without a records list, naming the shape',
      () async {
        final vm = _FakeXrayVm(
          answer: (_, _) => jsonEncode({'store': 'Product', 'total': 0}),
        );
        final bridge = XrayVmBridge(connection: vm);

        await expectLater(
          bridge.queryStore(XrayStoreQuery(store: 'Product')),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  startsWith(
                    'the X-Ray store answer carries no "records" list: ',
                  ),
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'answer the probe with {"store":…,"total":…,"records":'
                      '[{"key":…,"value":{…}}]}',
                ),
          ),
        );
      },
    );

    test('rejects a record whose value is not an object', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'store': 'Product',
          'records': [
            {'key': 'sku-1', 'value': 'not-an-object'},
          ],
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray store answer carries a String record value, '
                'not an object',
          ),
        ),
      );
    });

    test('rejects a record that is not an object, naming its type', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'store': 'Product',
          'records': ['not-an-object'],
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'the X-Ray store answer carries a String record, not an object',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('{"key":…,"value":{…}}'),
              ),
        ),
      );
    });

    test('tries every seam candidate and uses the one that answers', () async {
      final vm = _FakeXrayVm(
        available: const [
          XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
          XrayVmLibrary(id: 'libs/2', uri: 'package:other/src/zfa_xray.dart'),
        ],
        answer: (library, _) => library.uri == 'package:other/src/zfa_xray.dart'
            ? jsonEncode({
                'store': 'Product',
                'records': [
                  {
                    'key': 'sku-9',
                    'value': {'id': 'sku-9'},
                  },
                ],
              })
            : null,
      );
      final bridge = XrayVmBridge(connection: vm);

      final result = await bridge.queryStore(XrayStoreQuery(store: 'Product'));

      expect(result.records.single.key, 'sku-9');
      expect(vm.evaluated.map((entry) => entry.$1), [
        'package:app/src/zfa_xray.dart',
        'package:other/src/zfa_xray.dart',
      ]);
    });

    test('names every refusing seam library in the aggregate error', () async {
      final vm = _FakeXrayVm(
        available: const [
          XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
          XrayVmLibrary(id: 'libs/2', uri: 'package:other/src/zfa_xray.dart'),
        ],
        answer: (_, _) => null,
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                contains(
                  'package:app/src/zfa_xray.dart: no such probe in '
                  'package:app/src/zfa_xray.dart',
                ),
              )
              .having(
                (error) => error.message,
                'message',
                contains(
                  '; package:other/src/zfa_xray.dart: no such probe in '
                  'package:other/src/zfa_xray.dart',
                ),
              ),
        ),
      );
    });

    test(
      'quotes an adversarial store name into one inert Dart literal',
      () async {
        final vm = _FakeXrayVm(
          answer: (_, _) =>
              jsonEncode({'store': "x'); evil(", 'records': <Object?>[]}),
        );
        final bridge = XrayVmBridge(connection: vm);

        await bridge.queryStore(
          XrayStoreQuery(store: "x'); evil(\$boom\\", where: const []),
        );

        final expression = vm.evaluated.single.$2;
        expect(expression, startsWith("$kXrayQueryStoreProbe('"));
        expect(expression, endsWith("')"));
        expect(expression, contains(r"\'"));
        expect(expression, contains(r'\$'));
        expect(expression, contains(r'\\'));
        expect(_payloadOf(expression)['store'], "x'); evil(\$boom\\");
      },
    );
  });

  group('XrayVmBridge._decode failure envelope (#2144)', () {
    test(
      'surfaces the structured failure payload with its code and message',
      () async {
        // The emitted seam answers every escape as {"failure": <toWire>} with a
        // code and a message; the bridge must render that, not demand "error".
        final vm = _FakeXrayVm(
          answer: (_, _) => jsonEncode({
            'failure': {
              'code': 'xray.ui.unavailable',
              'message': 'No zuraffa_ui tree/diff hook is attached',
              'fixHint': 'attach the zuraffa_ui tree/diff hook',
            },
          }),
        );
        final bridge = XrayVmBridge(connection: vm);

        await expectLater(
          bridge.queryStore(XrayStoreQuery(store: 'Product')),
          throwsA(
            isA<ZfaMisuseError>()
                .having(
                  (error) => error.message,
                  'message',
                  'zfaXrayQueryStoreJson in package:app/src/zfa_xray.dart '
                      'refused: No zuraffa_ui tree/diff hook is attached '
                      '[xray.ui.unavailable]',
                )
                .having(
                  (error) => error.fixHint,
                  'fixHint',
                  'attach the zuraffa_ui tree/diff hook',
                ),
          ),
        );
      },
    );

    test('falls back to the generic hint when the structured failure carries none', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'failure': {'code': 'xray.internal', 'message': 'boom'},
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'zfaXrayQueryStoreJson in package:app/src/zfa_xray.dart '
                    'refused: boom [xray.internal]',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'fix the app-side probe failure the message names, then retry',
              ),
        ),
      );
    });
  });

  group('XrayVmBridge.dispatchIntent (#63)', () {
    test('dispatches the intent and returns the accepted outcome', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'intent': 'AddToCart',
          'accepted': true,
          'data': {'cartId': 'c-1'},
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      final outcome = await bridge.dispatchIntent(
        intent: 'AddToCart',
        arguments: const {'sku': 'sku-1'},
      );

      expect(outcome.intent, 'AddToCart');
      expect(outcome.accepted, isTrue);
      expect(outcome.data, {'cartId': 'c-1'});
      expect(outcome.rejection, isNull);
      expect(outcome.toToolJson().containsKey('rejection'), isFalse);
      final (_, expression) = vm.evaluated.single;
      expect(expression, startsWith('$kXrayDispatchIntentProbe('));
      expect(_payloadOf(expression), {
        'intent': 'AddToCart',
        'arguments': {'sku': 'sku-1'},
      });
    });

    test('returns a rejected outcome without throwing', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'intent': 'AddToCart',
          'accepted': false,
          'rejection': 'sku: expected String, got null',
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      final outcome = await bridge.dispatchIntent(intent: 'AddToCart');

      expect(outcome.accepted, isFalse);
      expect(outcome.rejection, contains('expected String'));
      expect(outcome.toToolJson()['accepted'], isFalse);
    });

    test('requires an intent name', () async {
      final bridge = XrayVmBridge(connection: _FakeXrayVm());

      await expectLater(
        bridge.dispatchIntent(intent: '  '),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.fixHint,
            'fixHint',
            contains('fromWire'),
          ),
        ),
      );
    });

    test('rejects an answer without an accepted verdict', () async {
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({'intent': 'AddToCart'}),
      );
      final bridge = XrayVmBridge(connection: vm);

      await expectLater(
        bridge.dispatchIntent(intent: 'AddToCart'),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray intent answer carries no boolean "accepted" verdict: '
                '{"intent":"AddToCart"}',
          ),
        ),
      );
    });
  });

  group('XrayVmBridge.dispatchIntent pending (#2144)', () {
    test('propagates the pending marker of an asynchronous dispatch', () async {
      // The emitted seam answers {"accepted":true,"pending":true} for an
      // asynchronous use case; the bridge must carry it through to the tool
      // JSON instead of dropping it.
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'intent': 'SyncCart',
          'accepted': true,
          'pending': true,
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      final outcome = await bridge.dispatchIntent(intent: 'SyncCart');

      expect(outcome.accepted, isTrue);
      expect(outcome.pending, isTrue);
      expect(outcome.toToolJson()['pending'], isTrue);
    });

    test('omits pending for a synchronous dispatch', () async {
      // Negative control: a synchronous answer carries no "pending" key, so
      // the tool JSON must not invent one.
      final vm = _FakeXrayVm(
        answer: (_, _) => jsonEncode({
          'intent': 'AddToCart',
          'accepted': true,
          'data': {'cartId': 'c-1'},
        }),
      );
      final bridge = XrayVmBridge(connection: vm);

      final outcome = await bridge.dispatchIntent(intent: 'AddToCart');

      expect(outcome.pending, isNull);
      expect(outcome.toToolJson().containsKey('pending'), isFalse);
    });
  });

  // The sweep grades this file operator by operator (`mutation-scope-catalog.xml`),
  // so each of these surfaces is pinned whole: a `contains` fragment leaves every
  // character outside it free for a mutant to change, and a diagnostic that
  // nobody reads back is the shape rule 14 calls a finding rather than an
  // exemption. Each test names the survivor it kills.
  group('XrayVmBridge diagnostics are pinned exactly (#63)', () {
    ZfaMisuseError misuse(void Function() body) {
      try {
        body();
      } on ZfaMisuseError catch (error) {
        return error;
      }
      fail('expected a ZfaMisuseError');
    }

    test(
      'a valid predicate and a descending-free ordering parse unchanged',
      () {
        // Kills the `||` at `descending != null && descending is! bool` (a
        // null `descending` must not throw) and the double negation at
        // `op is! String || !kXrayFilterOps.contains(op)` (a known op must not
        // throw).
        final query = XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'field': '/price', 'op': 'lt', 'value': 100},
          ],
          'orderBy': [
            {'field': '/price'},
          ],
        });

        expect(query.toToolJson(), {
          'store': 'Product',
          'where': [
            {'field': '/price', 'op': 'lt', 'value': 100},
          ],
          'orderBy': [
            {'field': '/price'},
          ],
        });
      },
    );

    test('the where fixHint is the pointer example, verbatim', () {
      final error = misuse(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'field': 'price', 'op': 'eq'},
          ],
        }),
      );

      expect(
        error.fixHint,
        'name the field as the generated descriptor points it, '
        'e.g. {"field":"/price","op":"lt","value":100}',
      );
    });

    test('the orderBy fixHint is the descending example, verbatim', () {
      final error = misuse(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'orderBy': [
            {'field': 'price'},
          ],
        }),
      );

      expect(
        error.fixHint,
        'name the field as the generated descriptor points it, '
        'e.g. {"field":"/price","descending":true}',
      );
    });

    test('the entry fixHint is the predicate example, verbatim', () {
      final error = misuse(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [1],
        }),
      );

      expect(error.message, '"where" entries must be objects, got int');
      expect(
        error.fixHint,
        'each entry names a field pointer and an op, '
        'e.g. {"field":"/price","op":"lt","value":100}',
      );
    });

    test('the slice diagnostics are verbatim', () {
      final error = misuse(
        () => XrayStoreQuery.parse({'store': 'Product', 'limit': -1}),
      );

      expect(error.message, '"limit" must be a non-negative integer, got -1');
      expect(error.fixHint, 'pass a whole number of records, e.g. "limit": 10');
    });

    test('the store-answer diagnostics are verbatim', () async {
      Future<ZfaMisuseError> failureFor(String answer) async {
        final bridge = XrayVmBridge(
          connection: _FakeXrayVm(answer: (_, _) => answer),
        );
        try {
          await bridge.queryStore(XrayStoreQuery(store: 'Product'));
        } on ZfaMisuseError catch (error) {
          return error;
        }
        fail('expected a ZfaMisuseError');
      }

      expect(
        (await failureFor(jsonEncode({'store': 'Product', 'total': 0})))
            .message,
        'the X-Ray store answer carries no "records" list: '
        '{"store":"Product","total":0}',
      );
      expect(
        (await failureFor(
          jsonEncode({
            'store': 'Product',
            'records': ['not-a-record'],
          }),
        )).message,
        'the X-Ray store answer carries a String record, not an object',
      );
      expect(
        (await failureFor(
          jsonEncode({
            'store': 'Product',
            'records': [
              {'key': 'sku-1', 'value': 7},
            ],
          }),
        )).message,
        'the X-Ray store answer carries a int record value, not an object',
      );
    });

    test('the intent-answer diagnostic is verbatim', () async {
      final bridge = XrayVmBridge(
        connection: _FakeXrayVm(
          answer: (_, _) => jsonEncode({'intent': 'AddToCart'}),
        ),
      );

      await expectLater(
        bridge.dispatchIntent(intent: 'AddToCart'),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            'the X-Ray intent answer carries no boolean "accepted" verdict: '
                '{"intent":"AddToCart"}',
          ),
        ),
      );
    });

    test('the aggregate seam diagnostics are verbatim', () async {
      final bridge = XrayVmBridge(
        connection: _FakeXrayVm(
          available: const [
            XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
            XrayVmLibrary(id: 'libs/2', uri: 'package:other/src/zfa_xray.dart'),
          ],
          answer: (_, _) => null,
        ),
      );

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'no X-Ray seam library could answer $kXrayQueryStoreProbe: '
                    'package:app/src/zfa_xray.dart: no such probe in '
                    'package:app/src/zfa_xray.dart; '
                    'package:other/src/zfa_xray.dart: no such probe in '
                    'package:other/src/zfa_xray.dart',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'expose $kXrayQueryStoreProbe as a top-level function in the '
                    'library ending "$kXraySeamLibrarySuffix" and run the app in a '
                    'debug/JIT VM that serves the VM service protocol',
              ),
        ),
      );
    });

    test('the missing-seam diagnostics are verbatim', () async {
      final bridge = XrayVmBridge(
        connection: _FakeXrayVm(
          available: const [
            XrayVmLibrary(id: 'libs/1', uri: 'package:app/main.dart'),
            XrayVmLibrary(id: 'libs/2', uri: 'dart:core'),
          ],
          answer: (_, _) => '{}',
        ),
      );

      await expectLater(
        bridge.queryStore(XrayStoreQuery(store: 'Product')),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'the running app carries no X-Ray probe library (a library '
                    'ending "$kXraySeamLibrarySuffix") among 2 loaded libraries',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'run the app with the v8 X-Ray probe enabled — the generated '
                    'zfa_xray library exposing $kXrayQueryStoreProbe and '
                    '$kXrayDispatchIntentProbe over the app ZfaStore and its '
                    'intents',
              ),
        ),
      );
    });

    test('the brief truncation boundary is 200 characters', () async {
      // The answer is echoed back through `_brief`, so its length pins both
      // halves of the boundary: exactly 200 characters come back whole (`<=`
      // is load-bearing) and 201 characters come back cut at 200 plus the
      // ellipsis (the cut index is 200, never a negative one).
      Future<String> messageFor(int storeLength) async {
        final answer = jsonEncode({'store': 'a' * storeLength, 'total': 0});
        final bridge = XrayVmBridge(
          connection: _FakeXrayVm(answer: (_, _) => answer),
        );
        try {
          await bridge.queryStore(XrayStoreQuery(store: 'Product'));
        } on ZfaMisuseError catch (error) {
          return error.message;
        }
        fail('expected a ZfaMisuseError');
      }

      const lead = 'the X-Ray store answer carries no "records" list: ';
      final atLimit = await messageFor(178);
      expect(atLimit.length, lead.length + 200);
      expect(atLimit, endsWith('"total":0}'));
      expect(atLimit, isNot(contains('…')));

      final overLimit = await messageFor(179);
      expect(overLimit, endsWith('…'));
      expect(overLimit.length, lead.length + 201);
    });
  });

  group('XrayVmBridge.close (#63)', () {
    test('releases the connection it was built over', () async {
      final vm = _FakeXrayVm(answer: (_, _) => '{}');
      final bridge = XrayVmBridge(connection: vm);

      await bridge.close();

      expect(vm.closed, isTrue);
    });
  });
}
