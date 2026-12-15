import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/xray_capability.dart';
import 'package:zuraffa_codegen/src/mcp/xray_vm_bridge.dart';

void main() {
  group('XrayCapability unit (#46)', () {
    test('advertises the four Xray tools', () {
      final capability = XrayCapability();
      final names = capability.tools.map((t) => t['name']).toList();
      expect(
        names,
        containsAll([
          'xray_query_store',
          'xray_dispatch_intent',
          'xray_tree',
          'xray_diff',
        ]),
      );
    });

    test('without a bridge every tool is unavailable', () async {
      final capability = XrayCapability();

      final result = await capability.call('xray_query_store', {
        'store': 'Product',
      });

      expect(result['isError'], true);
      expect((result['error'] as String), contains('--vm-service'));
    });

    test('xray_query_store returns the live records', () async {
      final capability = XrayCapability(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'store': 'Product',
              'total': 1,
              'records': [
                {
                  'key': 'sku-1',
                  'value': {'id': 'sku-1'},
                },
              ],
            }),
          ),
        ),
      );

      final result = await capability.call('xray_query_store', {
        'store': 'Product',
      });

      expect(result['count'], 1);
      expect(result['store'], 'Product');
    });

    test('xray_tree returns the app root', () async {
      final capability = XrayCapability(
        bridge: XrayVmBridge(
          connection: _FakeVm(
            () => jsonEncode({
              'root': {'id': 'n1', 'name': 'Scaffold'},
            }),
          ),
        ),
      );

      final result = await capability.call('xray_tree', {});

      expect(result['capability'], 'xray-tree');
      expect((result['root'] as Map)['name'], 'Scaffold');
    });
  });
}

/// The live-VM double: answers whatever [answer] returns.
final class _FakeVm implements XrayVmConnection {
  _FakeVm(this.answer);

  final String Function() answer;

  @override
  Future<List<XrayVmLibrary>> libraries() async => const [
    XrayVmLibrary(id: 'libs/1', uri: 'package:app/src/zfa_xray.dart'),
  ];

  @override
  Future<String> evaluateString({
    required XrayVmLibrary library,
    required String expression,
  }) async => answer();

  @override
  Future<void> close() async {}
}
