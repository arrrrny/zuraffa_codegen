import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import 'agent_workspace_ui_codec_registry.dart';

void main() {
  group('AgentWorkspaceUi', () {
    late Map<String, Object?> screen;

    /// Every node's contractId mapped to its nodeType, in document order.
    Map<String, String> contractIdsByNodeType(
      Object? node,
      Map<String, String> into,
    ) {
      if (node is! Map<Object?, Object?>) return into;
      final contractId = node['contractId'];
      final nodeType = node['nodeType'];
      if (contractId is String && nodeType is String) {
        into[contractId] = nodeType;
      }
      for (final value in node.values) {
        if (value is List<Object?>) {
          for (final item in value) {
            contractIdsByNodeType(item, into);
          }
        } else {
          contractIdsByNodeType(value, into);
        }
      }
      return into;
    }

    setUpAll(() {
      screen = jsonDecode(
        File('lib/src/presentation/dynamic_ui/agent_workspace_screen.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
    });

    test('is a v8 UiScreenDocument', () {
      expect(
        screen['schemaVersion'],
        AgentWorkspaceUiCodecRegistry.schemaVersion,
      );
      expect(screen['screenId'], AgentWorkspaceUiCodecRegistry.screenId);
      expect(screen['root'], isA<Map<Object?, Object?>>());
    });

    test('every node carries a unique contractId', () {
      final seen = <String>{};
      var count = 0;
      void walk(Object? node) {
        if (node is! Map<Object?, Object?>) return;
        // Opaque data maps (node properties copied verbatim) are not nodes:
        // only a map that declares a nodeType carries a contractId.
        final nodeType = node['nodeType'];
        if (nodeType is String) {
          final contractId = node['contractId'];
          expect(
            contractId,
            isA<String>(),
            reason: 'node $nodeType has no contractId',
          );
          expect(
            seen.add(contractId as String),
            isTrue,
            reason: 'duplicate contractId $contractId',
          );
          count++;
        }
        for (final value in node.values) {
          if (value is List<Object?>) {
            for (final item in value) {
              walk(item);
            }
          } else {
            walk(value);
          }
        }
      }

      walk(screen['root']);
      expect(count, greaterThan(0));
    });

    test('the codec registry covers every contractId', () {
      final byContractId = contractIdsByNodeType(
        screen['root'],
        <String, String>{},
      );
      expect(AgentWorkspaceUiCodecRegistry.codecs, equals(byContractId));
    });
  });
}
